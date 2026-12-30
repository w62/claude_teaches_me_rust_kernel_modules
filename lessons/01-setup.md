# 1. Setup

## The pieces

| Piece | Why it is needed |
|---|---|
| `rustc` 1.100.0 | Compiles the Rust code. Linux 7.4 needs at least 1.85.0. |
| `rust-src` | The kernel builds its own copy of Rust's `core` library from this source. |
| `bindgen` | Reads the kernel's C headers and generates Rust declarations. |
| Clang and LLD | Compile and link the C code (`LLVM=1`). GCC with Rust is less well supported. |
| QEMU and BusyBox | The VM, and a tiny userspace to run in it. |

The kernel uses some Rust features that are not yet stable, so a very new compiler can occasionally break the build. That is why the course pins a version. The kernel's own minimums are printed by:

```sh
linux/scripts/min-tool-version.sh rustc
```

`source env.sh` puts the project-local Rust on your `PATH` for that terminal only.

## The kernel build

`scripts/build-kernel.sh` runs two steps. The first starts from an almost empty configuration and adds the options in [`scripts/kernel.config`](../scripts/kernel.config). The second compiles. A small configuration builds much faster than a distribution's.

Output goes to `build/`, which keeps the source tree clean. Check that Rust is on:

```sh
grep CONFIG_RUST= build/.config
```

If `CONFIG_RUST` is ever missing, ask the kernel why:

```sh
make -C linux LLVM=1 O=$KDIR rustavailable
```

To change options, use the menu, then rebuild:

```sh
make -C linux LLVM=1 O=$KDIR menuconfig
scripts/build-kernel.sh
```

In `menuconfig`, press `/` to search for an option and see what it depends on.

## The VM

`scripts/run-vm.sh` packs BusyBox and your `.ko` files into a small in-memory filesystem and boots the kernel with it. Nothing is saved, so every boot starts clean. If the VM hangs, press `Ctrl-A` and then `X`.

## Editor support

rust-analyzer is installed in `.toolchain/`. Generate its project file for the hello module:

```sh
make -C build M=$PWD/modules/hello LLVM=1 rust-analyzer
```

Then start your editor from a terminal where you ran `source env.sh`, and open `modules/hello`.

Next: [Principles](02-principles.md)
