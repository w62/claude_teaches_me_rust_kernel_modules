# 3. Hello world

## The code

Open [`modules/hello/hello.rs`](../modules/hello/hello.rs). It has four parts.

**Imports**

```rust
use kernel::prelude::*;
```

The prelude brings in what almost every module needs: `module!`, `pr_info!`, `Result`, `KVec`, error codes and more.

**Metadata**

```rust
module! {
    type: Hello,
    name: "hello",
    authors: ["Course Student"],
    description: "Hello world in Rust",
    license: "GPL",
}
```

`type` names the struct that represents your loaded module. The macro generates the C entry points that the kernel looks for, plus the data `modinfo` shows. `license` matters: the kernel's Rust interfaces are exported only to GPL-compatible modules.

**Load**

```rust
struct Hello;

impl kernel::Module for Hello {
    fn init(_module: &'static ThisModule) -> Result<Self> {
        pr_info!("Hello, world!\n");
        Ok(Hello)
    }
}
```

The kernel calls `init` on load. If you return `Ok`, it keeps your struct until unload. If you return `Err`, the load fails and `insmod` reports the error. End log messages with `\n`.

**Unload**

```rust
impl Drop for Hello {
    fn drop(&mut self) {
        pr_info!("Goodbye, world!\n");
    }
}
```

There is no exit function. Unloading drops the struct.

If you know C modules, this maps directly:

| C | Rust |
|---|---|
| `module_init(f)` | `Module::init` |
| `module_exit(f)` | `Drop::drop` |
| `MODULE_LICENSE`, `MODULE_AUTHOR` | `module!` fields |
| Global variables for module state | Fields of your struct |
| `return -EINVAL;` | `Err(EINVAL)` |

## The Makefile

The key line in [`modules/hello/Makefile`](../modules/hello/Makefile) is `obj-m := hello.o`, meaning "build `hello` as a module". The build system finds `hello.rs` by itself. The rest hands over to the kernel's own build, because a module must be compiled with the same settings as the kernel that loads it. Cargo is not involved.

## Build it

```sh
source env.sh
make -C modules/hello
modinfo modules/hello/hello.ko
```

In the `modinfo` output, `vermagic` records which kernel the module was built for. A kernel with a different value refuses to load it.

## Run it

```sh
scripts/run-vm.sh modules/hello/hello.ko
```

At the VM prompt:

```sh
insmod hello.ko
lsmod
rmmod hello
poweroff -f
```

You should see:

```
hello: loading out-of-tree module taints kernel.
hello: Hello, world!
hello: Goodbye, world!
```

The "taints" line is normal. It marks that code from outside the kernel tree was loaded, so developers reading a bug report know. Messages appear directly on screen here; on a normal system, read them with `dmesg`.

For a quick automatic check, use `scripts/run-vm.sh --test modules/hello/hello.ko`. It ends with `RESULT: PASS`.

## Write it yourself

Copying teaches less than typing. Make `modules/mine/` with its own `mine.rs` and `Makefile`, and write the module without looking. Rename `hello` to `mine` in the Makefile and in `name:`. Then check it:

```sh
make -C modules/mine clippy
scripts/run-vm.sh --test modules/mine/mine.ko
```

`clippy` prints suggestions for more idiomatic code. No suggestions means it is happy.

Next: [Experiments](04-experiments.md)
