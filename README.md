# Ranata OS

**Arch Linux — Built for Gamers & Developers**

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Phase: 1](https://img.shields.io/badge/Phase-1%20%E2%80%94%20ISO%20Foundation-purple)]()

Ranata OS is an Arch Linux-based distribution optimized for **gaming** and **software development**. It combines the power of Arch Linux with a curated set of tools, custom optimizations, and a premium user experience.

## Features

### Gaming
- **linux-cachyos** kernel with BORE scheduler, fsync/futex2 patches
- **Steam + Proton-GE** pre-configured for Windows game compatibility
- **GameMode** automatic CPU/GPU optimization when gaming
- **MangoHud** performance overlay with FPS, temps, VRAM
- **Auto GPU driver detection** (NVIDIA, AMD, Intel)
- **zram** swap for more available RAM

### Development
- **Rust, Go, Python, Node.js, C/C++** toolchains pre-installed
- **Docker + Podman** rootless containers
- **Neovim** with LSP, treesitter, telescope (ready to code)
- **PostgreSQL, Redis, SQLite** local databases
- **Git + lazygit** for version control
- **50+ dev tools** out of the box

### Desktop Experience
- **Hyprland** — ultra-smooth Wayland compositor for gaming
- **KDE Plasma** — full-featured desktop for daily use
- **SDDM** login manager with Ranata theme
- **ranata-welcome** first-boot setup wizard
- **ranata-tune** one-click system optimization

### Package Management
- **rana** — custom package manager (pacman-compatible)
- **AUR** — full Arch User Repository access
- **[cachyos]** — optimized packages from CachyOS
- **[rana]** — Ranata OS custom packages

## Quick Start

```bash
# Download the ISO
wget https://repo.ranata.org/iso/ranata-os-2026.07-x86_64.iso

# Flash to USB
sudo dd if=ranata-os-2026.07-x86_64.iso of=/dev/sdX bs=4M status=progress

# Boot and install via Calamares
```

## Build from Source

```bash
git clone https://github.com/ranata-os/ranata-os.git
cd ranata-os
./iso/build.sh --docker    # or --native on Arch Linux
```

## System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| CPU | x86_64 quad-core 2.5GHz | 8-core 3.5GHz+ |
| RAM | 8GB | 16GB+ |
| GPU | Vulkan 1.2+ | Vulkan 1.3 (RTX 3000+/RX 6000+) |
| Storage | 64GB SSD | 256GB NVMe |

## Project Status

| Phase | Status | Description |
|-------|--------|-------------|
| 1 | 🚧 In Progress | ISO Foundation + Branding |
| 2 | 📋 Planned | rana Package Manager (Rust) |
| 3 | 📋 Planned | Gaming Stack + Kernel Tuning |
| 4 | 📋 Planned | Developer Toolchain + Dotfiles |
| 5 | 📋 Planned | UI/UX Theme + DE Config |
| 6 | 📋 Planned | CI/CD + Release Pipeline |

## License

GNU General Public License v3.0 — see [LICENSE](LICENSE)