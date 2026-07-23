// CLI definition using clap derive

use clap::{Parser, Subcommand};

#[derive(Parser)]
#[command(
    name = "rana",
    version = "0.1.0",
    about = "Ranata OS Package Manager",
    long_about = "Fast, parallel, Rust-powered package manager for Ranata OS.\nCompatible with pacman repositories and AUR.",
    after_help = "Examples:\n  rana install firefox vlc\n  rana search rust\n  rana update\n  rana info linux-cachyos"
)]
pub struct Cli {
    #[command(subcommand)]
    pub command: Commands,
}

#[derive(Subcommand)]
pub enum Commands {
    /// Install one or more packages
    #[command(alias = "i", visible_alias = "in")]
    Install {
        /// Package names to install
        #[arg(required = true, num_args = 1..)]
        packages: Vec<String>,

        /// Skip confirmation prompts
        #[arg(short = 'y', long)]
        noconfirm: bool,
    },

    /// Remove one or more packages
    #[command(alias = "rm", visible_alias = "remove")]
    Remove {
        /// Package names to remove
        #[arg(required = true, num_args = 1..)]
        packages: Vec<String>,

        /// Recursively remove dependencies
        #[arg(short = 'R', long)]
        recursive: bool,
    },

    /// Sync databases and upgrade all packages
    #[command(alias = "up", visible_alias = "upgrade")]
    Update {
        /// Only sync databases, don't upgrade
        #[arg(short = 's', long)]
        sync_only: bool,
    },

    /// Search for packages
    #[command(alias = "s")]
    Search {
        /// Search query
        #[arg(required = true)]
        query: String,
    },

    /// Show package information
    #[command(alias = "if")]
    Info {
        /// Package names
        #[arg(required = true, num_args = 1..)]
        packages: Vec<String>,
    },

    /// List installed packages
    #[command(alias = "ls")]
    List {
        /// Only show explicitly installed packages
        #[arg(short = 'e', long)]
        explicit: bool,
    },

    /// Clean package cache
    #[command(alias = "c")]
    Clean {
        /// Aggressive clean (remove all cached packages)
        #[arg(short = 'a', long)]
        aggressive: bool,
    },
}

pub fn build() -> Cli {
    Cli::parse()
}
