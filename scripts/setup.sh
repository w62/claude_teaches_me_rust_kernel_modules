#!/usr/bin/env bash
# Recreates everything that .gitignore leaves out: kernel source and Rust toolchain.
# Safe to re-run; it skips what already exists.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh

KERNEL_TAG=v7.4
RUST_VERSION=1.100.0

if [ ! -d linux ]; then
    git clone --depth 1 --branch "$KERNEL_TAG" \
        https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git linux
fi
if [ ! -x "$CARGO_HOME/bin/rustup" ]; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
        sh -s -- -y --no-modify-path --profile minimal --default-toolchain "$RUST_VERSION" \
            -c rust-src -c rustfmt -c clippy -c rust-analyzer
fi
[ -x "$CARGO_HOME/bin/bindgen" ] || cargo install --locked bindgen-cli

make -C linux LLVM=1 O="$KDIR" rustavailable
