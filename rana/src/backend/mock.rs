// Mock backend — for development/testing on non-Arch systems

use crate::backend::Backend;
use crate::package::{InstallReason, InstalledPackage, Package, SearchResult, Upgrade};
use anyhow::Result;

pub struct MockBackend;

impl MockBackend {
    pub fn new() -> Self {
        Self
    }

    fn mock_packages() -> Vec<Package> {
        vec![
            Package {
                name: "linux-cachyos".into(),
                version: "6.12.8-1".into(),
                repo: "cachyos".into(),
                description: "CachyOS optimized Linux kernel".into(),
                size: 140_000_000,
                url: "https://cachyos.org".into(),
                depends: vec!["linux-firmware".into()],
                provides: vec!["linux".into()],
                conflicts: vec![],
            },
            Package {
                name: "steam".into(),
                version: "1.0.0.81-1".into(),
                repo: "multilib".into(),
                description: "Digital distribution platform for games".into(),
                size: 3_200_000,
                url: "https://steampowered.com".into(),
                depends: vec!["lib32-systemd".into(), "lib32-mesa".into()],
                provides: vec![],
                conflicts: vec![],
            },
            Package {
                name: "firefox".into(),
                version: "135.0-1".into(),
                repo: "extra".into(),
                description: "Fast, safe, and private web browser".into(),
                size: 65_000_000,
                url: "https://mozilla.org/firefox".into(),
                depends: vec!["gtk3".into(), "libx11".into()],
                provides: vec!["www-browser".into()],
                conflicts: vec![],
            },
            Package {
                name: "rustup".into(),
                version: "1.27.1-1".into(),
                repo: "extra".into(),
                description: "Rust toolchain installer".into(),
                size: 2_500_000,
                url: "https://rustup.rs".into(),
                depends: vec!["curl".into()],
                provides: vec!["rust".into()],
                conflicts: vec![],
            },
            Package {
                name: "neovim".into(),
                version: "0.10.4-1".into(),
                repo: "extra".into(),
                description: "Hyperextensible Vim-based text editor".into(),
                size: 8_000_000,
                url: "https://neovim.io".into(),
                depends: vec!["libuv".into()],
                provides: vec!["vim".into()],
                conflicts: vec![],
            },
            Package {
                name: "python".into(),
                version: "3.13.2-1".into(),
                repo: "core".into(),
                description: "Python programming language".into(),
                size: 12_000_000,
                url: "https://python.org".into(),
                depends: vec![],
                provides: vec![],
                conflicts: vec![],
            },
            Package {
                name: "gamemode".into(),
                version: "1.8.2-1".into(),
                repo: "extra".into(),
                description: "Optimize system for gaming".into(),
                size: 150_000,
                url: "https://github.com/FeralInteractive/gamemode".into(),
                depends: vec!["dbus".into()],
                provides: vec![],
                conflicts: vec![],
            },
            Package {
                name: "mangohud".into(),
                version: "0.7.2-1".into(),
                repo: "extra".into(),
                description: "Vulkan/OpenGL overlay for FPS monitoring".into(),
                size: 1_200_000,
                url: "https://github.com/flightlessmango/MangoHud".into(),
                depends: vec!["vulkan-icd-loader".into(), "lib32-vulkan-icd-loader".into()],
                provides: vec![],
                conflicts: vec![],
            },
        ]
    }
}

impl Backend for MockBackend {
    fn resolve_deps(&self, packages: &[String]) -> Result<Vec<Package>> {
        let available = Self::mock_packages();
        let mut resolved = Vec::new();

        for name in packages {
            let pkg = available
                .iter()
                .find(|p| p.name == *name || p.provides.contains(name))
                .cloned()
                .ok_or_else(|| anyhow::anyhow!("Package not found: {}", name))?;

            // Add dependencies
            for dep in &pkg.depends {
                if !resolved
                    .iter()
                    .any(|p: &Package| p.name == *dep || p.provides.contains(dep))
                {
                    if let Some(dep_pkg) = available.iter().find(|p| p.name == *dep) {
                        resolved.push(dep_pkg.clone());
                    }
                }
            }

            resolved.push(pkg);
        }

        Ok(resolved)
    }

    fn install(&self, packages: &[Package], _noconfirm: bool) -> Result<()> {
        println!("Would install {} package(s):", packages.len());
        for pkg in packages {
            println!("  {}@{} ({})", pkg.name, pkg.version, pkg.repo);
        }
        println!("[MOCK] Installation simulated");
        Ok(())
    }

    fn remove(&self, packages: &[String], recursive: bool) -> Result<()> {
        println!("Would remove: {}", packages.join(", "));
        if recursive {
            println!("  (recursive: dependencies also removed)");
        }
        println!("[MOCK] Removal simulated");
        Ok(())
    }

    fn sync_databases(&self) -> Result<()> {
        println!("[MOCK] Databases synced");
        Ok(())
    }

    fn get_upgrades(&self) -> Result<Vec<Upgrade>> {
        Ok(vec![
            Upgrade {
                name: "linux-cachyos".into(),
                current_version: "6.12.8-1".into(),
                new_version: "6.13.0-1".into(),
                repo: "cachyos".into(),
                size: 140_000_000,
                url: "https://cachyos.org".into(),
            },
            Upgrade {
                name: "firefox".into(),
                current_version: "135.0-1".into(),
                new_version: "136.0-1".into(),
                repo: "extra".into(),
                size: 65_000_000,
                url: "https://mozilla.org".into(),
            },
        ])
    }

    fn upgrade(&self, packages: &[Upgrade]) -> Result<()> {
        for upg in packages {
            println!(
                "  {}: {} → {}",
                upg.name, upg.current_version, upg.new_version
            );
        }
        println!("[MOCK] Upgrade simulated");
        Ok(())
    }

    fn search(&self, query: &str) -> Result<Vec<SearchResult>> {
        let query = query.to_lowercase();
        Ok(Self::mock_packages()
            .into_iter()
            .filter(|p| {
                p.name.to_lowercase().contains(&query)
                    || p.description.to_lowercase().contains(&query)
            })
            .map(|p| SearchResult {
                name: p.name,
                repo: p.repo,
                version: p.version,
                description: p.description,
            })
            .collect())
    }

    fn info(&self, name: &str) -> Result<Package> {
        Self::mock_packages()
            .into_iter()
            .find(|p| p.name == name)
            .ok_or_else(|| anyhow::anyhow!("Package not found: {}", name))
    }

    fn list_all(&self) -> Result<Vec<InstalledPackage>> {
        Ok(vec![
            InstalledPackage {
                name: "base".into(),
                version: "3-2".into(),
                size: 0,
                reason: InstallReason::Explicit,
            },
            InstalledPackage {
                name: "linux-cachyos".into(),
                version: "6.12.8-1".into(),
                size: 140_000_000,
                reason: InstallReason::Explicit,
            },
            InstalledPackage {
                name: "systemd".into(),
                version: "257.3-1".into(),
                size: 12_000_000,
                reason: InstallReason::Dependency,
            },
        ])
    }

    fn list_explicit(&self) -> Result<Vec<InstalledPackage>> {
        Ok(self
            .list_all()?
            .into_iter()
            .filter(|p| matches!(p.reason, InstallReason::Explicit))
            .collect())
    }

    fn clean_cache(&self, aggressive: bool) -> Result<String> {
        if aggressive {
            Ok("156.4 MB freed (23 files removed)".into())
        } else {
            Ok("156.4 MB available to clean".into())
        }
    }
}
