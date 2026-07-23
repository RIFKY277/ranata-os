# Ranata OS — Architecture & Technical Decisions

## Overview

Ranata OS is an Arch Linux-based distribution optimized for gaming and software development. It uses a dual-desktop approach (Hyprland + KDE Plasma) and a custom package manager (`rana`) built in Rust.

## System Architecture

```
┌─────────────────────────────────────────────────────────┐
│                     Ranata OS ISO                        │
│  ┌──────────────────────────────────────────────────┐   │
│  │              Calamares Installer                   │   │
│  │  ┌──────────┐  ┌──────────┐  ┌────────────────┐   │   │
│  │  │ Welcome  │→ │ Partition│→ │ Package        │   │   │
│  │  │          │  │ (Btrfs)  │  │ Selection      │   │   │
│  │  └──────────┘  └──────────┘  └────────────────┘   │   │
│  └──────────────────────────────────────────────────┘   │
│                                                          │
│  ┌────────────┐  ┌──────────────┐  ┌────────────────┐   │
│  │ linux-     │  │ systemd-boot │  │ mkinitcpio     │   │
│  │ cachyos    │  │ (UEFI)       │  │ (zstd initrd)  │   │
│  └────────────┘  └──────────────┘  └────────────────┘   │
│                                                          │
│  ┌──────────────────────────────────────────────────┐   │
│  │  Desktop (user choice)                            │   │
│  │  ┌──────────────┐  ┌─────────────────────────┐   │   │
│  │  │ Hyprland     │  │ KDE Plasma (Wayland)    │   │   │
│  │  │ (Gaming)     │  │ (Daily driver)          │   │   │
│  │  └──────────────┘  └─────────────────────────┘   │   │
│  └──────────────────────────────────────────────────┘   │
│                                                          │
│  ┌────────────┐                                        │
│  │ rana       │  Package Manager (Rust, Phase 2)       │
│  │ (pacman)   │  Phase 1: bash wrapper → pacman        │
│  └────────────┘                                        │
└─────────────────────────────────────────────────────────┘
```

## Design Decisions

### 1. Arch Linux as Base
**Decision:** Use Arch Linux (not Debian/Ubuntu/Fedora) as the base.
**Rationale:**
- Rolling release = always latest packages for gaming (GPU drivers, Proton, Wine)
- AUR = largest user repository, no need to maintain all packages ourselves
- pacman = fast, simple, well-understood
- CachyOS provides an optimized kernel that we can use directly

### 2. Dual Desktop: Hyprland + KDE Plasma
**Decision:** Ship both Hyprland and KDE Plasma, let user choose at login.
**Rationale:**
- Hyprland: Wayland-native, VRR/FreeSync, ultra-low latency → ideal for gaming
- KDE Plasma: mature, feature-complete, familiar to new users
- Both share Wayland stack, no conflict
- User can switch via SDDM login screen

### 3. linux-cachyos as Default Kernel
**Decision:** Use CachyOS kernel instead of building from scratch.
**Rationale:**
- Already optimized: BORE scheduler, x86_64-v3, LTO, fsync/futex2
- Actively maintained by CachyOS team
- We add our own sysctl/modprobe tuning on top
- Future: may fork with additional gaming patches if needed

### 4. Btrfs with zstd Compression
**Decision:** Default filesystem is Btrfs with zstd:3 compression.
**Rationale:**
- Subvolumes (@, @home, @var, @snapshots) for clean organization
- zstd compression saves space (SSD) with minimal CPU overhead
- Snapshot support for system recovery
- Alternative: ext4 for simplicity (available in installer)

**Trade-off:** Btrfs has slightly higher CPU overhead vs ext4, but zstd level 3 is negligible on modern CPUs.

### 5. Phase 1: rana as Bash Wrapper
**Decision:** Phase 1 uses a bash script that wraps pacman. Phase 2 replaces with Rust.
**Rationale:**
- Immediate working package manager for the ISO
- User-facing command (`rana install`, etc.) is stable from day 1
- Backend swap is transparent to users
- Allows parallel development of Rust backend without blocking ISO builds

### 6. systemd-boot over GRUB
**Decision:** Use systemd-boot as default bootloader.
**Rationale:**
- Faster boot (no GRUB menu parsing, no modules to load)
- Native UEFI support, simpler configuration
- systemd integration
- GRUB still available as fallback for legacy BIOS

### 7. zram over zswap
**Decision:** Use zram (compressed RAM swap) instead of zswap (compressed disk swap).
**Rationale:**
- zram is faster (RAM-to-RAM compression vs disk I/O)
- zstd compression provides good ratio
- Size: ram/2 (default, configurable)
- Gaming benefit: less OOM during memory-heavy games

### 8. Performance Governor Spectrum
**Decision:** Auto-detect storage type for I/O scheduler, auto-switch CPU governor.
**Rationale:**
- NVMe → kyber scheduler (low latency, high throughput)
- SATA SSD → bfq scheduler (fairness + throughput)
- HDD → bfq scheduler
- CPU governor: performance during gaming, powersave on idle

## Package Repositories

```
Priority (highest to lowest):
1. [rana]     — Ranata OS custom packages (rana-base, rana-themes, etc.)
2. [cachyos]  — CachyOS optimized packages (kernel, gaming tools)
3. [core]     — Arch Linux core
4. [extra]    — Arch Linux extra
5. [multilib] — 32-bit libraries for gaming
6. [community]— AUR community packages
```

## Future Architecture (Phase 2+)

```
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│ rana (Rust)  │    │ ranata-      │    │ ranata-      │
│ Package Mgr  │    │ daemon       │    │ updater      │
│              │    │ (system      │    │ (delta       │
│ ┌──────────┐ │    │  optimizer)  │    │  updates)    │
│ │ libalpm  │ │    └──────────────┘    └──────────────┘
│ │ backend  │ │
│ └──────────┘ │
└──────────────┘
```