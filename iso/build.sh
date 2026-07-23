#!/usr/bin/env bash
#===========================================================
# build-iso.sh — Build Ranata OS ISO (full / minimal)
#===========================================================
# Usage: ./build-iso.sh [--docker|--native] [--variant full|minimal]
#===========================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
OUTPUT_DIR="$PROJECT_ROOT/iso/out"
WORK_DIR="/tmp/ranata-archiso"

MODE="--docker"
VARIANT="full"

# Parse args
for arg in "$@"; do
    case "$arg" in
        --docker) MODE="--docker" ;;
        --native) MODE="--native" ;;
        --variant=*) VARIANT="${arg#*=}" ;;
        --variant) shift; VARIANT="${1:-full}" ;;
        full|minimal|ai) VARIANT="$arg" ;;
    esac
done

# Select profile
case "$VARIANT" in
    full)
        ISO_PROFILE="$PROJECT_ROOT/iso/archiso"
        ISO_LABEL="RANATA_FULL"
        echo "→ Building Ranata OS FULL (Hyprland + KDE Plasma)"
        ;;
    minimal)
        ISO_PROFILE="$PROJECT_ROOT/iso/archiso-minimal"
        ISO_LABEL="RANATA_MINIMAL"
        # Ensure airootfs is populated from full profile
        if [ ! -d "$ISO_PROFILE/airootfs" ] || [ ! -f "$ISO_PROFILE/airootfs/etc/os-release" ]; then
            echo "→ Copying airootfs from full profile..."
            rsync -a "$PROJECT_ROOT/iso/archiso/airootfs/" "$ISO_PROFILE/airootfs/" 2>/dev/null || true
        fi
        echo "→ Building Ranata OS MINIMAL (Hyprland only)"
        ;;
    ai)
        ISO_PROFILE="$PROJECT_ROOT/iso/archiso-ai"
        if [ ! -d "$ISO_PROFILE/airootfs" ] || [ ! -f "$ISO_PROFILE/airootfs/etc/os-release" ]; then
            echo "→ Copying airootfs from full profile..."
            rsync -a "$PROJECT_ROOT/iso/archiso/airootfs/" "$ISO_PROFILE/airootfs/" 2>/dev/null || true
        fi
        echo "→ Building Ranata AI (AI/ML Workstation)"
        ;;
    *)
        echo "ERROR: Unknown variant '$VARIANT'. Use 'full', 'minimal', or 'ai'."
        exit 1
        ;;
esac

build_native() {
    echo "→ Building ISO natively (requires archiso)..."
    if ! command -v mkarchiso &>/dev/null; then
        echo "ERROR: mkarchiso not found. Install archiso package."
        exit 1
    fi

    sudo rm -rf "$WORK_DIR" "$OUTPUT_DIR/$VARIANT"
    mkdir -p "$OUTPUT_DIR/$VARIANT"

    sudo mkarchiso -v \
        -w "$WORK_DIR" \
        -o "$OUTPUT_DIR/$VARIANT" \
        "$ISO_PROFILE"

    echo ""
    echo "✓ ISO built successfully!"
    ls -lh "$OUTPUT_DIR/$VARIANT"/*.iso
}

build_docker() {
    echo "→ Building ISO inside Docker (Arch Linux container)..."
    echo "→ Building Docker image..."
    docker build -t ranata-iso-builder -f "$PROJECT_ROOT/scripts/Dockerfile.arch" "$PROJECT_ROOT" 2>&1 | tail -3

    echo "→ Running ISO build..."
    docker run --rm --privileged \
        -v "$PROJECT_ROOT:/workspace" \
        -v /dev:/dev \
        ranata-iso-builder \
        bash -c "
            mkdir -p /workspace/iso/out/$VARIANT
            rm -rf /tmp/ranata-archiso
            # Copy airootfs if minimal
            if [ '$VARIANT' = 'minimal' ] && [ ! -f '/workspace/iso/archiso-minimal/airootfs/etc/os-release' ]; then
                cp -a /workspace/iso/archiso/airootfs /workspace/iso/archiso-minimal/
            fi
            mkarchiso -v -w /tmp/ranata-archiso -o /workspace/iso/out/$VARIANT /workspace/iso/archiso${VARIANT:+-$VARIANT}
        "

    echo ""
    echo "✓ ISO built successfully!"
    ls -lh "$OUTPUT_DIR/$VARIANT"/*.iso 2>/dev/null || echo "Check iso/out/$VARIANT/ for the ISO file."
}

case "$MODE" in
    --native) build_native ;;
    --docker) build_docker ;;
    *) echo "Usage: $0 [--docker|--native] [full|minimal]"; exit 1 ;;
esac