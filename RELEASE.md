# Ranata OS — Release v0.1.0 (Pioneer)

**Release Date:** 2026-07-23
**Codename:** Pioneer
**Base:** Arch Linux (rolling)
**Kernel:** linux-cachyos 6.12.8
**License:** GNU General Public License v3.0

## About Ranata OS

Ranata OS is an Arch Linux-based distribution optimized for **gaming** and **software development**. It combines the power of Arch Linux with a curated set of tools, custom optimizations, and a premium user experience.

## What's Included

### Gaming
- Steam + Proton-GE pre-configured
- GameMode auto-CPU/GPU optimization
- MangoHud performance overlay
- Auto GPU driver detection (NVIDIA/AMD/Intel)
- Wine-staging + DXVK + VKD3D + Gamescope
- Lutris + Heroic Games Launcher
- 50+ gaming sysctl parameters
- I/O scheduler auto-detection

### Development
- Rust, Go, Python, Node.js, C/C++, Zig, Java, .NET
- Neovim with 14 plugins (LSP, Telescope, Treesitter)
- Docker + Podman (rootless) + Kubernetes + Helm
- PostgreSQL, Redis, SQLite, MariaDB
- Git + lazygit + delta + GitHub CLI
- 50+ dev tools out of the box

### Desktop
- Hyprland (Wayland, gaming-optimized, 120fps)
- KDE Plasma (Wayland, daily driver)
- Ranata Dark theme (Catppuccin Mocha Mauve)
- SDDM login screen with custom theme
- Waybar status bar, Wofi launcher, Dunst notifications
- 4 custom wallpapers (default, gaming, coding, dark)

### Package Management
- **rana** — custom package manager (Rust, 3.0 MB)
- 8 commands: install, remove, update, search, info, list, clean
- Parallel download (8 concurrent connections)
- Compatible with pacman + AUR

## System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| CPU | x86_64 quad-core 2.5 GHz | 8-core 3.5 GHz+ |
| RAM | 8 GB | 16 GB+ |
| GPU | Vulkan 1.2+ | Vulkan 1.3 (RTX 3000+/RX 6000+) |
| Storage | 64 GB SSD | 256 GB NVMe |
| Display | 1920×1080 @ 60 Hz | 2560×1440 @ 144 Hz+ |

## ISO Variants

| | Full | Minimal | AI |
|---|------|---------|-----|
| **Desktop** | Hyprland + KDE Plasma | Hyprland only | None (headless CLI) |
| **ISO size** | ~2.5 GB | ~1.0 GB | ~1.5 GB |
| **Install size** | ~15 GB | ~8 GB | ~8 GB |
| **RAM idle** | ~1.5 GB | ~800 MB | ~400 MB |
| **Target** | Daily driver + gaming + dev | Gaming-focused, lightweight | AI agent infrastructure |

```bash
# Build full
make iso-docker

# Build minimal
make iso-minimal-docker

# Build AI
make iso-ai-docker
```

## Installation

1. Download ISO from [releases](https://github.com/ranata-os/ranata-os/releases)
2. Flash to USB: `sudo dd if=ranata-os-*.iso of=/dev/sdX bs=4M status=progress`
3. Boot from USB (disable Secure Boot)
4. Follow Calamares installer
5. Reboot and run `ranata-welcome`

## Post-Install

```bash
# Full setup (gaming + coding)
ranata-welcome

# Or manual:
ranata-gaming-setup    # Gaming environment
ranata-dev-setup       # Developer environment
ranata-ai-setup         # AI/ML workstation
ranata-gen-wallpapers  # Generate wallpapers
```

## Known Issues

- NVIDIA Wayland: some applications may require `nvidia-drm.modeset=1`
- Secure Boot: not supported yet (planned for v0.2.0)
- ISO size: ~2.5 GB (dual DE increases size)

## Links

- Website: https://ranata.org
- GitHub: https://github.com/ranata-os/ranata-os
- Issues: https://github.com/ranata-os/ranata-os/issues
- Documentation: https://ranata.org/docs