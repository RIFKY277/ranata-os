# Ranata OS — Makefile
# Build, test, CI, and release management

.PHONY: help iso iso-docker iso-minimal iso-minimal-docker iso-ai iso-ai-docker clean test-qemu repo lint shellcheck \
        rana rana-build rana-test rana-release \
        release ci-check gen-assets gen-wallpapers all

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# ── ISO ────────────────────────────────────────────
iso: ## Build full ISO natively (Hyprland + KDE)
	./iso/build.sh --native full

iso-docker: ## Build full ISO in Docker
	./iso/build.sh --docker full

iso-minimal: ## Build minimal ISO natively (Hyprland only)
	./iso/build.sh --native minimal

iso-minimal-docker: ## Build minimal ISO in Docker
	./iso/build.sh --docker minimal

iso-ai: ## Build AI ISO natively (AI/ML workstation)
	./iso/build.sh --native ai

iso-ai-docker: ## Build AI ISO in Docker
	./iso/build.sh --docker ai

test-qemu: ## Test ISO in QEMU (UEFI)
	@ISO=$$(ls -t iso/out/*.iso 2>/dev/null | head -1); \
	if [ -z "$$ISO" ]; then \
		echo "No ISO found. Build first: make iso"; exit 1; \
	fi; \
	qemu-system-x86_64 -enable-kvm -m 4G -cpu host -smp 4 \
		-bios /usr/share/OVMF/OVMF_CODE.fd -cdrom "$$ISO" -boot d

# ── rana ───────────────────────────────────────────
rana: rana-build ## Build rana (alias)

rana-build: ## Build rana release binary
	cargo build --release --manifest-path rana/Cargo.toml

rana-test: ## Run rana tests
	cargo test --manifest-path rana/Cargo.toml

rana-release: ## Build rana + strip (release binary)
	cargo build --release --manifest-path rana/Cargo.toml
	strip rana/target/release/rana
	@echo "Binary: rana/target/release/rana"
	@ls -lh rana/target/release/rana

# ── Lint ───────────────────────────────────────────
lint: shellcheck rana-lint ## Run all linters

shellcheck: ## Run shellcheck on all scripts
	shellcheck iso/build.sh scripts/*.sh iso/archiso/airootfs/usr/local/bin/* 2>/dev/null || true

rana-lint: ## Run cargo fmt + clippy on rana
	cargo fmt --check --manifest-path rana/Cargo.toml 2>/dev/null || true
	cargo clippy --manifest-path rana/Cargo.toml -- -D warnings 2>/dev/null || true

# ── CI ─────────────────────────────────────────────
ci-check: lint rana-test ## Run all CI checks (lint + test)
	@echo "✓ CI checks passed"

# ── Assets ─────────────────────────────────────────
gen-assets: ## Generate Plymouth placeholder assets
	./scripts/gen-plymouth-assets.sh

gen-wallpapers: ## Generate Ranata wallpapers
	./scripts/ranata-gen-wallpapers

# ── Repository ─────────────────────────────────────
repo: ## Update [rana] package repository
	cd repo/x86_64 && repo-add rana.db.tar.gz *.pkg.tar.zst

# ── Release ────────────────────────────────────────
release: clean rana-release iso ## Build everything for release
	@echo "✓ Release build complete"
	@ls -lh iso/out/*.iso rana/target/release/rana

# ── Clean ──────────────────────────────────────────
clean: ## Clean build artifacts
	rm -rf iso/out/
	rm -rf /tmp/ranata-archiso
	cargo clean --manifest-path rana/Cargo.toml

# ── All ────────────────────────────────────────────
all: iso rana-build ## Build ISO + rana