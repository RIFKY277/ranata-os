#!/usr/bin/env bash
# Ranata OS Minimal — archiso profile (Hyprland only, lightweight)
# shellcheck disable=SC2034

iso_name="ranata-os-minimal"
iso_label="RANATA_MIN_$(date +%Y%m)"
iso_publisher="Ranata OS <https://ranata.org>"
iso_application="Ranata OS Minimal Installer"
iso_version="$(date +%Y.%m.%d)"
install_dir="ranata"
buildmodes=('iso')
bootmodes=('bios.syslinux.mbr' 'bios.syslinux.eltorito'
           'uefi-x64.systemd-boot.esp'
           'uefi-x64.systemd-boot.eltorito')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '19' '-b' '1M')
bootstrap_tarball_compression=(zstd -c -T0 --long -19)
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/usr/local/bin/rana"]="0:0:755"
  ["/usr/local/bin/ranata-welcome"]="0:0:755"
  ["/usr/local/bin/ranata-tune"]="0:0:755"
)