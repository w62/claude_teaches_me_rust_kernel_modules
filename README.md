# Rust Linux kernel modules: a hands-on course

You will build a Linux 7.4 kernel with Rust support, write a "hello world" module, load it in a virtual machine, and break it on purpose to see how the kernel reacts.

**You should know:** basic Rust (ownership, traits, `Result`, `Drop`) and basic shell use. No kernel experience is needed.

## Quick start

Everything is already set up. From this directory:

```sh
source env.sh                 # once per terminal
make -C modules/hello         # build the module
scripts/run-vm.sh --test      # load and unload every built module in a VM
scripts/run-vm.sh             # or explore by hand; quit with: poweroff -f
```

## Lessons

| # | Lesson | You will |
|---|---|---|
| 1 | [Setup](lessons/01-setup.md) | understand the toolchain, kernel build and VM |
| 2 | [Principles](lessons/02-principles.md) | learn how kernel Rust differs from ordinary Rust |
| 3 | [Hello world](lessons/03-hello-world.md) | write, build, load and unload a module |
| 4 | [Experiments](lessons/04-experiments.md) | add a parameter, handle errors, trigger a panic safely |
| 5 | [Next projects and resources](lessons/05-next-steps.md) | choose what to build next |

## What is where

| Path | Contents |
|---|---|
| `linux/` | Kernel source, tag v7.4 (shallow clone) |
| `build/` | Kernel build output, including `.config` |
| `modules/hello/` | The hello world module |
| `modules/hello_param/` | Worked solution for lesson 4 |
| `scripts/` | Setup, kernel build and VM scripts |
| `.toolchain/` | Rust and bindgen, local to this project |

`linux/`, `build/` and `.toolchain/` are in `.gitignore`. To recreate them, run `scripts/setup.sh` and then `scripts/build-kernel.sh`.

## One safety rule

**Load modules only in the VM.** A module bug can crash or corrupt the kernel it runs in. These modules are built for the course kernel, so your WSL2 kernel should refuse them anyway, but don't try to get around that.
