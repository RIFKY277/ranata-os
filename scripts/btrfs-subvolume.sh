#!/usr/bin/env bash
#===========================================================
# btrfs-subvolume.sh — Create Ranata OS Btrfs subvolume layout
#===========================================================
# Usage: sudo ./btrfs-subvolume.sh /dev/sdX
# Creates: @, @home, @var, @snapshots subvolumes with zstd
#===========================================================
set -euo pipefail

GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

if [ "$(id -u)" -ne 0 ]; then
    echo -e "${RED}ERROR: Must run as root${NC}"
    exit 1
fi

DEVICE="${1:-}"
if [ -z "$DEVICE" ]; then
    echo "Usage: $0 <device>"
    echo "Example: $0 /dev/nvme0n1p2"
    exit 1
fi

if [ ! -b "$DEVICE" ]; then
    echo -e "${RED}ERROR: $DEVICE is not a block device${NC}"
    exit 1
fi

echo -e "${CYAN}→ Formatting $DEVICE as Btrfs with zstd compression...${NC}"
mkfs.btrfs -f -L "ranata" "$DEVICE"

echo -e "${CYAN}→ Mounting and creating subvolumes...${NC}"
MOUNT_POINT="/mnt/ranata"
mkdir -p "$MOUNT_POINT"

mount -o compress=zstd,noatime,discard=async "$DEVICE" "$MOUNT_POINT"

# Create Ranata subvolume layout
btrfs subvolume create "$MOUNT_POINT/@"
btrfs subvolume create "$MOUNT_POINT/@home"
btrfs subvolume create "$MOUNT_POINT/@var"
btrfs subvolume create "$MOUNT_POINT/@snapshots"

# Create mount points
umount "$MOUNT_POINT"
mkdir -p "$MOUNT_POINT"/{home,var,.snapshots}

# Mount with optimal flags
mount -o compress=zstd,noatime,discard=async,subvol=@ "$DEVICE" "$MOUNT_POINT"
mkdir -p "$MOUNT_POINT"/{home,var,.snapshots,boot}
mount -o compress=zstd,noatime,discard=async,subvol=@home "$DEVICE" "$MOUNT_POINT/home"
mount -o compress=zstd,noatime,discard=async,subvol=@var "$DEVICE" "$MOUNT_POINT/var"
mount -o compress=zstd,noatime,discard=async,subvol=@snapshots "$DEVICE" "$MOUNT_POINT/.snapshots"

echo -e "${GREEN}✓ Btrfs subvolume layout created at $MOUNT_POINT${NC}"
echo ""
echo "  Mounted subvolumes:"
echo "    @          → /"
echo "    @home      → /home"
echo "    @var       → /var"
echo "    @snapshots → /.snapshots"
echo ""
echo "  Mount options: compress=zstd,noatime,discard=async"
echo ""
echo "  Next: Run 'pacstrap /mnt/ranata base base-devel' to install system"