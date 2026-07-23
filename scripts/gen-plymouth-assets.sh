#!/usr/bin/env bash
#===========================================================
# gen-plymouth-assets.sh — Generate placeholder Plymouth assets
#===========================================================
# Uses ImageMagick to create bg.png and logo.png for Plymouth theme
# Install: sudo pacman -S imagemagick
#===========================================================
set -euo pipefail

OUTPUT_DIR="${1:-iso/archiso/airootfs/usr/share/ranata/plymouth/themes/ranata}"
mkdir -p "$OUTPUT_DIR"

# Background: dark purple gradient (1920x1080)
echo "→ Generating background (bg.png)..."
convert -size 1920x1080 \
    gradient:'#1a0a2e'-'#0d0520' \
    "$OUTPUT_DIR/bg.png"

# Logo: Ranata text (placeholder, centered)
echo "→ Generating logo (logo.png)..."
convert -size 400x100 xc:transparent \
    -fill '#6e3ab4' -font Helvetica-Bold -pointsize 48 \
    -gravity center -annotate 0 'RANATA' \
    "$OUTPUT_DIR/logo.png"

echo "✓ Plymouth assets generated in $OUTPUT_DIR"
echo ""
echo "  Replace bg.png and logo.png with proper Ranata branding assets"
echo "  before building the release ISO."