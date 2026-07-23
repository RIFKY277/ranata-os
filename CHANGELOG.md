# Ranata OS — Changelog

## [0.1.0] — 2026-07-23 (Pioneer)

### Added
- **ISO Variants:** Full (Hyprland+KDE), Minimal (Hyprland only), AI (AI/ML Workstation)
- **AI Stack:** Headless agent-native OS — LangChain, CrewAI, AutoGen, MCP, Ollama, Qdrant
- **ranata-agent:** Agent manager daemon (create, list, status, API gateway)
- **ranata-ai-setup:** 6-step agent infrastructure (GPU, frameworks, LLM, vector DB, MCP, agent manager)
- **ISO Foundation:** archiso profile with Ranata branding, systemd-boot + syslinux
- **System Optimization:** BBR, zram, zstd, btrfs subvolume layout, parallel boot
- **rana Package Manager:** Rust CLI with 8 commands (install, remove, update, search, info, list, clean)
- **Gaming Stack:** linux-cachyos, Steam, Proton-GE, GameMode, MangoHud, GPU auto-detect
- **Kernel Tuning:** 50+ gaming sysctl parameters, I/O scheduler auto-detect (NVMe→kyber, SATA→bfq)
- **Developer Toolchain:** 50+ tools, Neovim (14 plugins), Zsh (60+ aliases), tmux, Git, Docker, K8s
- **UI/UX:** Ranata Dark theme (Catppuccin Mocha Mauve), GTK/Qt, SDDM, Waybar, Wofi, Dunst
- **Hyprland:** 100+ keybindings, 10 workspaces, blur, animations, gaming rules
- **KDE Plasma:** RanataDark color scheme, Konsole profile, Kate editor, KWin shortcuts
- **Calamares:** Installer branding, Btrfs subvolume layout, auto-partitioning
- **CI/CD:** GitHub Actions (ISO build, rana binary, lint, release)
- **Documentation:** Architecture, build guide, decisions log, README, LICENSE (GPLv3)

### Technical Decisions
- Arch Linux base (rolling release, AUR, CachyOS kernel)
- Dual DE: Hyprland (gaming) + KDE Plasma (daily)
- Package manager: rana (Rust) — Phase 1 bash wrapper, Phase 2 Rust MVP
- Filesystem: Btrfs with zstd:3, subvolume layout (@, @home, @var, @snapshots)
- Boot: systemd-boot (UEFI), syslinux (BIOS fallback)
- I/O: kyber (NVMe), bfq (SATA/HDD), auto-detect