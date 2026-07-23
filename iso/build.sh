#!/usr/bin/env bash
#===========================================================
# build-iso.sh — Build Ranata OS ISO
#===========================================================
# Usage: ./build-iso.sh [--docker|--native]
#   --docker : Build inside Arch Linux Docker container
#   --native : Build on native Arch Linux system
#===========================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ISO_PROFILE="$PROJECT_ROOT/iso/archiso"
OUTPUT_DIR="$PROJECT_ROOT/iso/out"
WORK_DIR="/tmp/ranata-archiso"

MODE="${1:---docker}"

build_native() {
    echo "→ Building ISO natively (requires archiso)..."
    if ! command -v mkarchiso &>/dev/null; then
        echo "ERROR: mkarchiso not found. Install archiso package."
        exit 1
    fi

    sudo rm -rf "$WORK_DIR" "$OUTPUT_DIR"
    mkdir -p "$OUTPUT_DIR"

    sudo mkarchiso -v \
        -w "$WORK_DIR" \
        -o "$OUTPUT_DIR" \
        "$ISO_PROFILE"

    echo ""
    echo "✓ ISO built successfully!"
    ls -lh "$OUTPUT_DIR"/*.iso
}

build_docker() {
    echo "→ Building ISO inside Docker (Arch Linux container)..."
    echo "→ Building Docker image first..."
    docker build -t ranata-iso-builder -f "$PROJECT_ROOT/scripts/Dockerfile.arch" "$PROJECT_ROOT"

    echo "→ Running ISO build in container..."
    docker run --rm --privileged \
        -v "$PROJECT_ROOT:/workspace" \
        -v /dev:/dev \
        ranata-iso-builder \
        bash -c "
            cd /workspace
            mkdir -p iso/out
            rm -rf /tmp/ranata-archiso
            mkarchiso -v -w /tmp/ranata-archiso -o /workspace/iso/out /workspace/iso/archiso
        "

    echo ""
    echo "✓ ISO built successfully!"
    ls -lh "$OUTPUT_DIR"/*.iso 2>/dev/null || echo "Check iso/out/ for the ISO file."
}

case "$MODE" in
    --native)
        build_native
        ;;
    --docker)
        build_docker
        ;;
    *)
        echo "Usage: $0 [--docker|--native]"
        exit 1
        ;;
esac