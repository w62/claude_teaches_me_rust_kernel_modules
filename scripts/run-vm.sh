#!/usr/bin/env bash
# Boot the course kernel in QEMU with some modules in /modules.
#   scripts/run-vm.sh [file.ko ...]           interactive shell (quit: poweroff -f, or Ctrl-A then X)
#   scripts/run-vm.sh --test [file.ko ...]    insmod + rmmod each module, print the log, power off
# With no files, every .ko under modules/ is included. The VM is disposable.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh

mode=shell
if [ "${1:-}" = --test ]; then mode=test; shift; fi
if [ $# -eq 0 ]; then
    mapfile -t kos < <(find modules -name '*.ko')
else
    kos=("$@")
fi
[ -f "$KDIR/arch/x86/boot/bzImage" ] || { echo "Run scripts/build-kernel.sh first" >&2; exit 1; }

root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir -p "$root"/fs/{bin,proc,sys,dev,tmp,modules}
cp "$(command -v busybox)" "$root/fs/bin/busybox"
for ko in "${kos[@]}"; do cp "$ko" "$root/fs/modules/"; done

cat > "$root/fs/init" <<'INIT'
#!/bin/busybox sh
/bin/busybox --install -s /bin
export PATH=/bin
mount -t proc proc /proc
mount -t sysfs sys /sys
mount -t devtmpfs dev /dev
mount -t debugfs debug /sys/kernel/debug
dmesg -n 8    # show module messages on the console as they happen
cd /modules
if grep -q course.test /proc/cmdline; then
    echo; echo "TEST start"
    fails=0
    set -- *.ko
    [ -e "$1" ] || { echo "TEST no modules found"; set --; fails=1; }
    for ko; do
        name=${ko%.ko}
        insmod "$ko" && echo "TEST $name: insmod ok" || { echo "TEST $name: insmod FAILED"; fails=1; }
        lsmod | grep "^$name "
        rmmod "$name" && echo "TEST $name: rmmod ok" || { echo "TEST $name: rmmod FAILED"; fails=1; }
    done
    dmesg -n 1    # keep kernel messages from splitting the verdict line
    sleep 1
    echo; echo "TEST verdict: fails=$fails"
    poweroff -f
fi
echo
echo "Course VM, kernel $(uname -r). Modules are in /modules:"
ls
setsid cttyhack sh
poweroff -f
INIT
chmod +x "$root/fs/init"
(cd "$root/fs" && find . | cpio -o -H newc --quiet | gzip -1) > "$root/initrd.gz"

accel=(); [ -w /dev/kvm ] && accel=(-enable-kvm -cpu host)
append="console=ttyS0 panic=-1 quiet"
if [ $mode = test ]; then append+=" course.test"; fi
run=(qemu-system-x86_64 "${accel[@]}" -m 512 -smp 2 -nographic -no-reboot
    -kernel "$KDIR/arch/x86/boot/bzImage" -initrd "$root/initrd.gz" -append "$append")
if [ $mode = shell ]; then "${run[@]}"; exit; fi

timeout 60 "${run[@]}" < /dev/null | tr -d '\r' |
    sed -n '/^TEST start/,$p' | tee "$root/log" || true
# Pass only if every step worked and the kernel complained about nothing.
if ! grep -q '^TEST verdict: fails=0$' "$root/log" ||
    grep -qE 'BUG:|kernel BUG|WARNING:|Oops|panicked|possible recursive' "$root/log"; then
    echo "RESULT: FAIL"; exit 1
fi
echo "RESULT: PASS"
