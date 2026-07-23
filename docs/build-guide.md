# Ranata OS — Build Guide

## Prerequisites

### Option A: Build on Arch Linux (native)
```bash
# Install build tools
sudo pacman -S archiso

# Build ISO
cd ranata-os
sudo ./iso/build.sh --native
```

### Option B: Build on Ubuntu/Debian (Docker)
```bash
# Install Docker
sudo apt install docker.io
sudo systemctl enable --now docker

# Build ISO
cd ranata-os
./iso/build.sh --docker
```

## Build Output

ISO file will be at: `iso/out/ranata-os-*.iso`

## Testing the ISO

### QEMU (UEFI)
```bash
qemu-system-x86_64 \
  -enable-kvm \
  -m 4G \
  -cpu host \
  -smp 4 \
  -bios /usr/share/OVMF/OVMF_CODE.fd \
  -cdrom iso/out/ranata-os-*.iso \
  -boot d
```

### VirtualBox
1. Create new VM: Arch Linux (64-bit), 4GB RAM, 50GB disk
2. Enable EFI in Settings → System
3. Mount ISO and boot

## Directory Structure

```
ranata-os/
├── iso/
│   ├── archiso/           # archiso profile
│   │   ├── profiledef.sh  # ISO metadata
│   │   ├── packages.x86_64 # Package list
│   │   ├── pacman.conf    # Build-time pacman config
│   │   ├── airootfs/      # Overlay filesystem
│   │   │   ├── etc/       # System configs
│   │   │   └── usr/       # Custom scripts
│   │   ├── efiboot/       # systemd-boot config
│   │   └── syslinux/      # BIOS boot config
│   └── build.sh           # Build script
├── repo/                  # Custom [rana] repository
├── configs/               # User configs (Hyprland, KDE, etc)
├── rana/                  # Package manager (Rust, Phase 2)
├── scripts/               # Utility scripts
├── docs/                  # Documentation
└── themes/                # Ranata themes
```

## Post-Install

After booting the installed system:

```bash
# Run welcome wizard
ranata-welcome

# Or manually:
rana update
rana install steam gamemode mangohud
rana install neovim rustup go python
```