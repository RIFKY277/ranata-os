# Ranata OS — Makefile
# Build, test, and manage the Ranata OS distribution

.PHONY: help iso iso-docker clean test-qemu repo update-skill

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

iso: ## Build ISO natively (requires Arch Linux + archiso)
	./iso/build.sh --native

iso-docker: ## Build ISO in Docker container (Ubuntu/Debian compatible)
	./iso/build.sh --docker

clean: ## Clean build artifacts
	rm -rf iso/out/
	rm -rf /tmp/ranata-archiso

test-qemu: ## Test ISO in QEMU (UEFI)
	@ISO=$$(ls -t iso/out/*.iso 2>/dev/null | head -1); \
	if [ -z "$$ISO" ]; then \
		echo "No ISO found. Build first: make iso"; \
		exit 1; \
	fi; \
	qemu-system-x86_64 \
		-enable-kvm \
		-m 4G \
		-cpu host \
		-smp 4 \
		-bios /usr/share/OVMF/OVMF_CODE.fd \
		-cdrom "$$ISO" \
		-boot d

repo: ## Update [rana] package repository
	cd repo/x86_64 && repo-add rana.db.tar.gz *.pkg.tar.zst

gen-assets: ## Generate placeholder Plymouth assets
	./scripts/gen-plymouth-assets.sh

shellcheck: ## Run shellcheck on all scripts
	shellcheck iso/build.sh scripts/*.sh iso/archiso/airootfs/usr/local/bin/*

update-skill: ## Update the rify-os-build skill with current project structure
	@echo "Skill should be updated manually via skill_manage."