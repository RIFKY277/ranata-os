#!/usr/bin/env bash
# Test rana (Rust) against the mock backend
set -euo pipefail

cd "$(dirname "$0")/.."

echo "=== rana test suite ==="
echo ""

# Build
echo "→ Building rana..."
cargo build --release 2>&1
echo ""

BIN="./target/release/rana"

# Test 1: help
echo "--- Test 1: rana help ---"
$BIN --help
echo ""

# Test 2: version
echo "--- Test 2: rana --version ---"
$BIN --version
echo ""

# Test 3: search
echo "--- Test 3: rana search ---"
$BIN search rust
echo ""

# Test 4: install (mock)
echo "--- Test 4: rana install ---"
$BIN install -y steam firefox
echo ""

# Test 5: info
echo "--- Test 5: rana info ---"
$BIN info linux-cachyos
echo ""

# Test 6: update
echo "--- Test 6: rana update ---"
$BIN update
echo ""

# Test 7: list
echo "--- Test 7: rana list ---"
$BIN list
echo ""

# Test 8: remove
echo "--- Test 8: rana remove ---"
$BIN remove -R firefox
echo ""

# Test 9: clean
echo "--- Test 9: rana clean ---"
$BIN clean
echo ""

# Test 10: aliases
echo "--- Test 10: aliases ---"
$BIN i neovim
$BIN s python
$BIN up -s
$BIN ls
echo ""

echo "=== All tests passed ==="