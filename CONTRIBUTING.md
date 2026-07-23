# Contributing to Ranata OS

## Getting Started

```bash
git clone https://github.com/ranata-os/ranata-os.git
cd ranata-os
```

## Project Structure

```
ranata-os/
├── iso/archiso/          # ISO build profile
├── rana/                  # Package manager (Rust)
├── packages/              # PKGBUILD files
├── configs/               # Dotfiles & system configs
├── scripts/               # Utility scripts
├── docs/                  # Documentation
├── themes/                # Visual assets
└── .github/workflows/     # CI/CD pipelines
```

## Development

### Build ISO
```bash
./iso/build.sh --docker    # On Ubuntu/Debian
./iso/build.sh --native    # On Arch Linux
```

### Build rana
```bash
cd rana
cargo build --release
cargo test
```

### Run linters
```bash
shellcheck scripts/*.sh iso/build.sh
cargo fmt --check --manifest-path rana/Cargo.toml
cargo clippy --manifest-path rana/Cargo.toml
```

## Commit Convention

- `Phase X: short description` — major feature phase
- `fix: description` — bug fixes
- `docs: description` — documentation
- `ci: description` — CI/CD changes

## Pull Request Process

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/name`)
3. Make your changes
4. Run linters and tests
5. Commit with descriptive message
6. Push and open a PR against `main`
7. Ensure CI passes (GitHub Actions)

## Code Style

- **Shell:** POSIX-compatible, shellcheck clean, 4-space indent
- **Rust:** `cargo fmt` + `cargo clippy` (no warnings)
- **Lua:** 2-space indent, `stylua` formatted
- **Config:** TOML/INI/JSON where appropriate
- **Docs:** Markdown, 80-char lines

## Adding New Packages

1. Create `packages/<name>/PKGBUILD`
2. Follow Arch packaging guidelines
3. Add to `iso/archiso/packages.x86_64` if needed in ISO
4. Update appropriate meta-package (rana-base, rana-gaming, rana-devtools, rana-themes)

## Questions?

- Open an issue: https://github.com/ranata-os/ranata-os/issues
- Documentation: https://ranata.org/docs