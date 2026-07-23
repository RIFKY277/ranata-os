// libalpm backend — delegates to pacman via libalpm FFI
// Only compiles on Arch Linux with `--features alpm`

use crate::backend::Backend;
use crate::package::{InstallReason, InstalledPackage, Package, SearchResult, Upgrade};
use anyhow::{anyhow, Result};

pub struct AlpmBackend {
    handle: alpm::Alpm,
}

impl AlpmBackend {
    pub fn new() -> Result<Self> {
        let handle = alpm::Alpm::new("/", "/var/lib/pacman")
            .map_err(|e| anyhow!("Failed to initialize libalpm: {}", e))?;

        // Register sync databases
        for db in handle.syncdbs() {
            let _ = handle.register_syncdb(db.name(), alpm::SigLevel::default())?;
        }

        Ok(Self { handle })
    }
}

impl Backend for AlpmBackend {
    fn resolve_deps(&self, packages: &[String]) -> Result<Vec<Package>> {
        let mut resolved = Vec::new();
        let mut to_resolve: Vec<String> = packages.to_vec();

        while let Some(name) = to_resolve.pop() {
            let pkg = self
                .handle
                .syncdbs()
                .iter()
                .find_map(|db| db.pkg(name.as_str()).ok())
                .ok_or_else(|| anyhow!("Package not found: {}", name))?;

            resolved.push(Package {
                name: pkg.name().to_string(),
                version: pkg.version().to_string(),
                repo: pkg.db().map(|d| d.name().to_string()).unwrap_or_default(),
                description: pkg.desc().unwrap_or("").to_string(),
                size: pkg.isize() as u64,
                url: pkg.url().unwrap_or("").to_string(),
                depends: pkg.depends().iter().map(|d| d.name().to_string()).collect(),
                provides: pkg
                    .provides()
                    .iter()
                    .map(|d| d.name().to_string())
                    .collect(),
                conflicts: pkg
                    .conflicts()
                    .iter()
                    .map(|d| d.name().to_string())
                    .collect(),
            });

            // Add unresolved deps to the queue
            for dep in pkg.depends() {
                let dep_name = dep.name().to_string();
                if !resolved
                    .iter()
                    .any(|p| p.name == dep_name || p.provides.contains(&dep_name))
                {
                    to_resolve.push(dep_name);
                }
            }
        }

        resolved.reverse();
        Ok(resolved)
    }

    fn install(&self, packages: &[Package], noconfirm: bool) -> Result<()> {
        let mut tx = self.handle.trans_init(alpm::TransFlag::default())?;

        for pkg in packages {
            let p = self
                .handle
                .syncdbs()
                .iter()
                .find_map(|db| db.pkg(pkg.name.as_str()).ok())
                .ok_or_else(|| anyhow!("Package not found in repos: {}", pkg.name))?;
            tx.add_pkg(p)?;
        }

        tx.prepare()?;
        tx.commit()?;
        let _ = noconfirm;
        Ok(())
    }

    fn remove(&self, packages: &[String], recursive: bool) -> Result<()> {
        let flags = if recursive {
            alpm::TransFlag::RECURSIVE
        } else {
            alpm::TransFlag::default()
        };

        let mut tx = self.handle.trans_init(flags)?;

        for name in packages {
            let pkg = self
                .handle
                .localdb()
                .pkg(name.as_str())
                .map_err(|_| anyhow!("Package not installed: {}", name))?;
            tx.add_pkg(pkg)?;
        }

        tx.prepare()?;
        tx.commit()?;
        Ok(())
    }

    fn sync_databases(&self) -> Result<()> {
        for db in self.handle.syncdbs() {
            db.update(false)?;
        }
        Ok(())
    }

    fn get_upgrades(&self) -> Result<Vec<Upgrade>> {
        let mut upgrades = Vec::new();

        for db in self.handle.syncdbs() {
            for pkg in db.pkgs() {
                let pkgs = pkg?;
                let name = pkgs.name();

                if let Ok(local) = self.handle.localdb().pkg(name) {
                    if alpm::vercmp(pkgs.version(), local.version()) > 0 {
                        upgrades.push(Upgrade {
                            name: name.to_string(),
                            current_version: local.version().to_string(),
                            new_version: pkgs.version().to_string(),
                            repo: pkgs.db().map(|d| d.name().to_string()).unwrap_or_default(),
                            size: pkgs.isize() as u64,
                            url: pkgs.url().unwrap_or("").to_string(),
                        });
                    }
                }
            }
        }

        Ok(upgrades)
    }

    fn upgrade(&self, packages: &[Upgrade]) -> Result<()> {
        let mut tx = self.handle.trans_init(alpm::TransFlag::default())?;

        for upg in packages {
            let pkg = self
                .handle
                .syncdbs()
                .iter()
                .find_map(|db| db.pkg(upg.name.as_str()).ok())
                .ok_or_else(|| anyhow!("Package not found: {}", upg.name))?;
            tx.add_pkg(pkg)?;
        }

        tx.prepare()?;
        tx.commit()?;
        Ok(())
    }

    fn search(&self, query: &str) -> Result<Vec<SearchResult>> {
        let mut results = Vec::new();
        let re = regex::Regex::new(&regex::escape(query).replace("\\*", ".*"))?;

        for db in self.handle.syncdbs() {
            for pkg in db.pkgs() {
                let pkg = pkg?;
                let name = pkg.name();
                let desc = pkg.desc().unwrap_or("");

                if re.is_match(name) || re.is_match(desc) {
                    results.push(SearchResult {
                        name: name.to_string(),
                        repo: db.name().to_string(),
                        version: pkg.version().to_string(),
                        description: desc.to_string(),
                    });
                }
            }
        }

        Ok(results)
    }

    fn info(&self, name: &str) -> Result<Package> {
        let pkg = self
            .handle
            .syncdbs()
            .iter()
            .find_map(|db| db.pkg(name).ok())
            .or_else(|| self.handle.localdb().pkg(name).ok())
            .ok_or_else(|| anyhow!("Package not found: {}", name))?;

        Ok(Package {
            name: pkg.name().to_string(),
            version: pkg.version().to_string(),
            repo: pkg
                .db()
                .map(|d| d.name().to_string())
                .unwrap_or_else(|| "local".into()),
            description: pkg.desc().unwrap_or("").to_string(),
            size: pkg.isize() as u64,
            url: pkg.url().unwrap_or("").to_string(),
            depends: pkg.depends().iter().map(|d| d.name().to_string()).collect(),
            provides: pkg
                .provides()
                .iter()
                .map(|d| d.name().to_string())
                .collect(),
            conflicts: pkg
                .conflicts()
                .iter()
                .map(|d| d.name().to_string())
                .collect(),
        })
    }

    fn list_all(&self) -> Result<Vec<InstalledPackage>> {
        let mut packages = Vec::new();
        for pkg in self.handle.localdb().pkgs() {
            let pkg = pkg?;
            packages.push(InstalledPackage {
                name: pkg.name().to_string(),
                version: pkg.version().to_string(),
                size: pkg.isize() as u64,
                reason: match pkg.reason() {
                    alpm::PkgReason::Explicit => InstallReason::Explicit,
                    _ => InstallReason::Dependency,
                },
            });
        }
        Ok(packages)
    }

    fn list_explicit(&self) -> Result<Vec<InstalledPackage>> {
        Ok(self
            .list_all()?
            .into_iter()
            .filter(|p| matches!(p.reason, InstallReason::Explicit))
            .collect())
    }

    fn clean_cache(&self, aggressive: bool) -> Result<String> {
        let cache_dir = dirs::cache_dir()
            .unwrap_or_else(|| std::path::PathBuf::from("/var/cache"))
            .join("pacman/pkg");

        let mut freed: u64 = 0;
        if cache_dir.exists() {
            for entry in std::fs::read_dir(&cache_dir)? {
                let entry = entry?;
                let path = entry.path();
                if path
                    .extension()
                    .map_or(false, |e| e == "tar" || e == "xz" || e == "zst")
                {
                    if let Ok(meta) = entry.metadata() {
                        freed += meta.len();
                        if aggressive {
                            std::fs::remove_file(&path)?;
                        }
                    }
                }
            }
        }

        if aggressive {
            Ok(format!(
                "{:.1} MB ({} files removed)",
                freed as f64 / 1_000_000.0,
                if freed > 0 { "all" } else { "0" }
            ))
        } else {
            Ok(format!(
                "{:.1} MB available to clean",
                freed as f64 / 1_000_000.0
            ))
        }
    }
}
