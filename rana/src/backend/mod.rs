// Backend abstraction — allows swapping between real libalpm and mock

use crate::package::{InstalledPackage, Package, SearchResult, Upgrade};
use anyhow::Result;

/// Trait that all package manager backends must implement
pub trait Backend: Send + Sync {
    /// Resolve dependencies for a list of packages
    fn resolve_deps(&self, packages: &[String]) -> Result<Vec<Package>>;

    /// Install packages
    fn install(&self, packages: &[Package], noconfirm: bool) -> Result<()>;

    /// Remove packages
    fn remove(&self, packages: &[String], recursive: bool) -> Result<()>;

    /// Sync package databases
    fn sync_databases(&self) -> Result<()>;

    /// Get list of upgradable packages
    fn get_upgrades(&self) -> Result<Vec<Upgrade>>;

    /// Upgrade packages
    fn upgrade(&self, packages: &[Upgrade]) -> Result<()>;

    /// Search for packages
    fn search(&self, query: &str) -> Result<Vec<SearchResult>>;

    /// Get package info
    fn info(&self, name: &str) -> Result<Package>;

    /// List all installed packages
    fn list_all(&self) -> Result<Vec<InstalledPackage>>;

    /// List explicitly installed packages
    fn list_explicit(&self) -> Result<Vec<InstalledPackage>>;

    /// Clean package cache
    fn clean_cache(&self, aggressive: bool) -> Result<String>;
}

pub mod mock;

#[cfg(feature = "alpm")]
pub mod alpm;

/// Get the appropriate backend for the current system
pub fn get_backend() -> Result<Box<dyn Backend>> {
    #[cfg(feature = "alpm")]
    {
        match alpm::AlpmBackend::new() {
            Ok(b) => return Ok(Box::new(b)),
            Err(e) => {
                eprintln!("Warning: libalpm unavailable ({}), falling back to mock", e);
            }
        }
    }

    Ok(Box::new(mock::MockBackend::new()))
}
