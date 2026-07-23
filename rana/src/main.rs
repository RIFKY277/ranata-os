// rana — Ranata OS Package Manager
// Phase 2 MVP: CLI + parallel download + libalpm backend
//
// Architecture:
//   main.rs  →  cli.rs (clap)  →  backend (alpm / mock)
//                              →  download.rs (parallel HTTP)
//                              →  output.rs (progress bars, colors)

mod backend;
mod cli;
mod download;
mod output;
mod package;

use crate::package::Package;
use anyhow::Result;
use cli::Commands;

#[tokio::main]
async fn main() -> Result<()> {
    let cli = cli::build();

    match cli.command {
        Commands::Install {
            packages,
            noconfirm,
        } => {
            cmd_install(&packages, noconfirm).await?;
        }
        Commands::Remove {
            packages,
            recursive,
        } => {
            cmd_remove(&packages, recursive).await?;
        }
        Commands::Update { sync_only } => {
            cmd_update(sync_only).await?;
        }
        Commands::Search { query } => {
            cmd_search(&query).await?;
        }
        Commands::Info { packages } => {
            cmd_info(&packages).await?;
        }
        Commands::List { explicit } => {
            cmd_list(explicit).await?;
        }
        Commands::Clean { aggressive } => {
            cmd_clean(aggressive).await?;
        }
    }

    Ok(())
}

async fn cmd_install(packages: &[String], noconfirm: bool) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    output::info(&format!("Installing: {}", packages.join(", ")));

    // Resolve dependencies
    let to_install = backend.resolve_deps(packages)?;

    // Download packages in parallel
    let spinner = output::spinner("Downloading packages...");
    download::fetch_packages(&to_install).await?;
    spinner.finish_with_message("Packages downloaded");

    // Install
    let spinner = output::spinner("Installing packages...");
    backend.install(&to_install, noconfirm)?;
    spinner.finish_with_message("Installation complete");

    output::success(&format!("{} package(s) installed", to_install.len()));
    Ok(())
}

async fn cmd_remove(packages: &[String], recursive: bool) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    output::warn(&format!("Removing: {}", packages.join(", ")));
    backend.remove(packages, recursive)?;
    output::success(&format!("{} package(s) removed", packages.len()));
    Ok(())
}

async fn cmd_update(sync_only: bool) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    output::info("Syncing package databases...");
    backend.sync_databases()?;

    if sync_only {
        output::success("Databases synced");
        return Ok(());
    }

    let upgrades = backend.get_upgrades()?;
    if upgrades.is_empty() {
        output::success("System is up to date");
        return Ok(());
    }

    output::info(&format!("{} package(s) to upgrade", upgrades.len()));
    for pkg in &upgrades {
        println!(
            "  {} {} → {}",
            pkg.name, pkg.current_version, pkg.new_version
        );
    }

    let pkg_list: Vec<Package> = upgrades
        .iter()
        .map(|u| Package {
            name: u.name.clone(),
            version: u.new_version.clone(),
            repo: u.repo.clone(),
            description: String::new(),
            size: u.size,
            url: u.url.clone(),
            depends: vec![],
            provides: vec![],
            conflicts: vec![],
        })
        .collect();
    let spinner = output::spinner("Downloading updates...");
    download::fetch_packages(&pkg_list).await?;
    spinner.finish_with_message("Updates downloaded");

    let spinner = output::spinner("Applying updates...");
    backend.upgrade(&upgrades)?;
    spinner.finish_with_message("Upgrade complete");

    output::success("System updated");
    Ok(())
}

async fn cmd_search(query: &str) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    output::info(&format!("Searching for: {}", query));
    let results = backend.search(query)?;

    if results.is_empty() {
        output::warn("No packages found");
        return Ok(());
    }

    for pkg in &results {
        println!(
            "  {} {}/{} {}",
            colored::Colorize::bold(colored::Colorize::cyan(pkg.name.as_str())),
            colored::Colorize::dimmed(pkg.repo.as_str()),
            colored::Colorize::dimmed(pkg.version.as_str()),
            colored::Colorize::dimmed(pkg.description.as_str())
        );
    }

    output::info(&format!("{} result(s)", results.len()));
    Ok(())
}

async fn cmd_info(packages: &[String]) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    for pkg_name in packages {
        match backend.info(pkg_name) {
            Ok(info) => {
                println!(
                    "{}",
                    colored::Colorize::bold(colored::Colorize::cyan(info.name.as_str()))
                );
                println!("  Version    : {}", info.version);
                println!("  Repository : {}", info.repo);
                println!("  Size       : {}", info.size);
                println!("  URL        : {}", info.url);
                println!("  Description: {}", info.description);
                if !info.depends.is_empty() {
                    println!("  Depends    : {}", info.depends.join(", "));
                }
                println!();
            }
            Err(_) => {
                output::warn(&format!("Package not found: {}", pkg_name));
            }
        }
    }
    Ok(())
}

async fn cmd_list(explicit: bool) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    let packages = if explicit {
        backend.list_explicit()?
    } else {
        backend.list_all()?
    };

    output::info(&format!("{} installed package(s)", packages.len()));
    for pkg in &packages {
        println!(
            "  {} {}",
            pkg.name,
            colored::Colorize::dimmed(pkg.version.as_str())
        );
    }
    Ok(())
}

async fn cmd_clean(aggressive: bool) -> Result<()> {
    output::banner();
    let backend = backend::get_backend()?;

    let spinner = output::spinner("Cleaning package cache...");
    let freed = backend.clean_cache(aggressive)?;
    spinner.finish_with_message("Cache cleaned");

    output::success(&format!("Freed {}", freed));
    Ok(())
}
