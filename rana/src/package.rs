// Package types used across the rana ecosystem

use serde::{Deserialize, Serialize};

/// Represents a package available for installation
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Package {
    pub name: String,
    pub version: String,
    pub repo: String,
    pub description: String,
    pub size: u64,
    pub url: String,
    pub depends: Vec<String>,
    pub provides: Vec<String>,
    pub conflicts: Vec<String>,
}

/// Represents an upgradeable package
#[derive(Debug, Clone)]
pub struct Upgrade {
    pub name: String,
    pub current_version: String,
    pub new_version: String,
    pub repo: String,
    pub size: u64,
    pub url: String,
}

/// Package search result (lightweight)
#[derive(Debug, Clone)]
pub struct SearchResult {
    pub name: String,
    pub repo: String,
    pub version: String,
    pub description: String,
}

/// Installed package listing
#[derive(Debug, Clone)]
pub struct InstalledPackage {
    pub name: String,
    pub version: String,
    #[allow(dead_code)]
    pub size: u64,
    pub reason: InstallReason,
}

#[derive(Debug, Clone)]
pub enum InstallReason {
    Explicit,
    Dependency,
}

impl std::fmt::Display for Package {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{} {} ({})", self.name, self.version, self.repo)
    }
}
