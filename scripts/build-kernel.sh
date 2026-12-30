#!/usr/bin/env bash
# Configure (first run only) and build the course kernel into build/.
# JOBS=4 scripts/build-kernel.sh   limits parallelism if memory is tight.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
mk() { make -C linux LLVM=1 O="$KDIR" -j"${JOBS:-$(nproc)}" "$@"; }

if [ ! -f "$KDIR/.config" ]; then
    mkdir -p "$KDIR"
    mk KCONFIG_ALLCONFIG="$COURSE/scripts/kernel.config" allnoconfig
fi
grep -q '^CONFIG_RUST=y' "$KDIR/.config" || {
    echo "CONFIG_RUST is off. Diagnose with: make -C linux LLVM=1 O=$KDIR rustavailable" >&2
    exit 1
}
mk bzImage modules
echo "Built $KDIR/arch/x86/boot/bzImage"
