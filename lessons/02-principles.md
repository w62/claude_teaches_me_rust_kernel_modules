# 2. Principles

## What a module is

A module is code the kernel loads into itself while running. It has no `main`. The kernel calls it once on load and once on unload; in between, it runs only when something calls into it, such as a program reading its device file.

It shares one address space with the rest of the kernel. A stray pointer in a program kills that program. A stray pointer in a module can corrupt anything. This is the main argument for Rust here.

## The layers

```
your module          safe Rust
    |
kernel crate         safe wrappers, called "abstractions"   linux/rust/kernel/
    |
bindings crate       generated unsafe declarations          build/rust/bindings/
    |
C kernel             the existing functions
```

Drivers should use the `kernel` crate and never call `bindings` directly. If a wrapper is missing, the expected fix is to write one. The `unsafe` code then sits in one reviewed place, and every driver on top can stay mostly safe.

For an example, compare `linux/rust/kernel/sync/lock/mutex.rs` with `linux/include/linux/mutex.h`.

## How it differs from ordinary Rust

| Ordinary Rust | Kernel Rust | Why |
|---|---|---|
| `std` | `core` plus the `kernel` crate | `std` needs an operating system beneath it |
| Crates from crates.io | Only what is in the kernel tree | The kernel has no external dependencies |
| `println!` | `pr_info!`, `pr_err!`, `dev_info!` | Output goes to the kernel log |
| `Box`, `Vec` | `KBox`, `KVec` | You choose how memory is allocated |
| `vec.push(x)` | `vec.push(x, GFP_KERNEL)?` | Allocation can fail, and you must handle it |
| Any error type | `Error`, such as `EINVAL` | Matches C's negative error numbers |
| A panic unwinds or exits | A panic is a kernel bug | There is nothing to fall back to |

## Five ideas to remember

**1. Allocation takes flags.** `GFP_KERNEL` means "you may sleep while finding memory". It is right for most code. Where sleeping is forbidden, such as while holding a spinlock, use `GFP_ATOMIC`.

**2. Know whether you may sleep.** Interrupt handlers and spinlock holders must not sleep, and taking a `Mutex` may sleep. The Rust compiler does not catch this mistake in normal builds. The course kernel enables `DEBUG_ATOMIC_SLEEP`, which reports it when it happens.

**3. Avoid anything that can panic.** `unwrap()`, `expect()` and out-of-range indexing can all panic. Use `?`, `.get(i)` and `checked_add` instead. Lesson 4 shows what a panic looks like.

**4. Cleanup is `Drop`.** C modules undo each setup step by hand, often with `goto` chains. In Rust, returning early from `init` drops whatever was already built, and unloading drops the module's own struct.

**5. Some data must not move.** A C `struct mutex` holds pointers to itself, so moving it would break them. The kernel builds such values directly in their final place, using `Pin`, `#[pin_data]` and `try_pin_init!`. Hello world does not need this, but almost every real driver does. Recognise the syntax for now:

```rust
#[pin_data]
struct Shared {
    #[pin]
    value: Mutex<u32>,
}

// `<-` means "initialise this field in place".
let shared = KBox::pin_init(
    pin_init!(Shared { value <- new_mutex!(0) }),
    GFP_KERNEL,
)?;
```

## What Rust does and does not give you

In safe code, Rust prevents use-after-free, data races, and forgetting to take or release a lock, provided the wrappers beneath are correct. It does **not** prevent deadlocks, logic errors, leaks, or sleeping where you must not.

When you do write `unsafe`, kernel style requires a `// SAFETY:` comment explaining why the call is sound.

## Internal interfaces change

The kernel promises stability to programs, not to modules. Rust interfaces move especially fast, so tutorials from a year ago often no longer compile. When in doubt, trust `linux/rust/kernel/` and `linux/samples/rust/` in this directory over anything online, including this course.

## Check yourself

1. Why does `push` take a second argument and return a `Result`?
2. A driver needs a C function with no Rust wrapper. Where should the `unsafe` go?
3. `init` creates A, then fails creating B. Who cleans up A?

<details><summary>Answers</summary>

1. The caller chooses how the allocator may behave, and allocation can fail.
2. In a new abstraction in the `kernel` crate, not in the driver.
3. Rust does. Returning the error drops A.

</details>

Next: [Hello world](03-hello-world.md)
