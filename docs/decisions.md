# Ranata OS — Technical Decisions Log

## 2026-07-23: Project Kickoff

### Decision 1: Base Distribution
**Choice:** Arch Linux (via archiso)
**Alternatives considered:**
- Debian/Ubuntu: too slow release cycle for gaming GPU drivers
- Fedora: good but smaller gaming community
- openSUSE: excellent but less AUR-like ecosystem
- From scratch: too much work, no benefit for gaming
**Rationale:** Arch provides rolling release (latest GPU drivers, Proton, Wine), AUR compatibility, and CachyOS already provides an optimized kernel. We build on top, not from scratch.

### Decision 2: Default Desktop Environment
**Choice:** Both Hyprland + KDE Plasma (user-selectable via SDDM)
**Alternatives considered:**
- Hyprland only: too niche, steep learning curve for new users
- KDE only: heavier, less gaming-optimized compositor
- GNOME: too opinionated, hard to customize for gaming
**Trade-off:** ISO size increases (~1GB extra for KDE), but user gets choice.

### Decision 3: Kernel
**Choice:** linux-cachyos (CachyOS kernel)
**Rationale:** Pre-optimized with BORE scheduler, x86_64-v3, LTO, fsync/futex2 patches. We add our own sysctl and modprobe tuning on top. Saves 2-3 weeks of kernel building/testing.

### Decision 4: I/O Scheduler
**Choice:** Auto-detect (kyber for NVMe, bfq for others)
**Rationale:** kyber is latency-optimized for NVMe (good for gaming), bfq provides fairness for SATA/HDD. Detection is done by ranata-tune script.

### Decision 5: Filesystem
**Choice:** Btrfs with zstd:3 default, ext4 as alternative
**Rationale:** Subvolume layout is clean, zstd compression saves space, snapshots enable recovery. ext4 is offered for users who prefer simplicity.

### Decision 6: Package Manager Strategy
**Choice:** Phase 1 bash wrapper → Phase 2 Rust implementation
**Rationale:** Immediate working package manager for ISO, transparent backend swap later. Users only see `rana` command from day 1.

### Decision 7: Bootloader
**Choice:** systemd-boot (UEFI default), syslinux (BIOS fallback)
**Rationale:** systemd-boot is faster, simpler, and default on modern systems. syslinux only for legacy BIOS.

### Decision 8: Compression
**Choice:** zstd everywhere (squashfs, initramfs, btrfs, zram)
**Rationale:** zstd provides the best speed/ratio trade-off. Level 19 for ISO squashfs (one-time compression), level 3 for runtime (btrfs).

### Decision 9: RAM Compression
**Choice:** zram (ram/2) with zstd
**Rationale:** zram is faster than zswap (no disk I/O). ram/2 is a good default that doesn't starve applications. Gaming benefit: less OOM.

### Decision 10: Network
**Choice:** NetworkManager + BBR congestion control
**Rationale:** NetworkManager is the standard for desktop Linux. BBR provides better throughput for game downloads (Steam, etc.).

## Open Questions

1. Should we provide a "generic" ISO (x86_64) and "optimized" ISO (x86_64-v3/v4)?
   → Deferred to Phase 3. Start with x86_64-v3 default.
2. Should we maintain our own mirror or rely on CachyOS + Arch mirrors?
   → Use CachyOS + Arch mirrors for now. Add [rana] repo later.
3. NVIDIA driver: open-source (nouveau/nvk) vs proprietary?
   → Default to proprietary (nvidia-dkms) for gaming performance. Offer open-source as option.