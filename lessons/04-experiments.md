# 4. Experiments

Work in your own copy from lesson 3, or edit `modules/hello/hello.rs`. After each change, build the module and run it in the VM.

## 1. Add a parameter and an error

**Task:** accept a parameter `count` from 1 to 10. Store the squares of 1 to `count` in the module's struct. Refuse to load for any other value. Print the squares on unload.

Hints:
- Look at `params:` in `linux/samples/rust/rust_minimal.rs`.
- Read the value with `module_parameters::count.value()`.
- Your struct needs a `KVec<u32>` field.
- Return `Err(EINVAL)` for a bad value.

Compare with the solution in [`modules/hello_param/`](../modules/hello_param/hello_param.rs), then try it:

```sh
make -C modules/hello_param
scripts/run-vm.sh modules/hello_param/hello_param.ko
```

```
/modules # insmod hello_param.ko count=5
hello_param: Hello! Stored 5 squares
/modules # rmmod hello_param
hello_param: Goodbye! My squares were [1, 4, 9, 16, 25]
/modules # insmod hello_param.ko count=99
hello_param: count must be 1 to 10, got 99
insmod: can't insert 'hello_param.ko': Invalid argument
```

The error message appears twice in the VM because BusyBox's `insmod` retries by a second method when the first fails.

Notice that nothing frees `squares`. Dropping the struct does it, and so would a failed `push` partway through `init`.

## 2. Forget the allocation flags

Put this in `init`:

```rust
let mut v = KVec::new();
v.push(1);
```

It does not compile:

```
error[E0061]: this method takes 2 arguments but 1 argument was supplied
```

In kernel Rust you cannot allocate without saying how. Fix it with `v.push(1, GFP_KERNEL)?;`.

## 3. Cause a panic

Put this in `init`:

```rust
let mut v = KVec::new();
v.push(1, GFP_KERNEL)?;
let i = v.len() + 5;
pr_info!("{}\n", v[i]);
```

It compiles. Loading it gives:

```
rust_kernel: panicked at hello.rs:22:27:
index out of bounds: the len is 1 but the index is 6
------------[ cut here ]------------
kernel BUG at rust/helpers/bug.c:7!
Oops: invalid opcode: 0000 [#1] SMP
```

(Your line number may differ.) How to read it:

- The first two lines give the exact place and reason.
- "Oops" means the kernel hit a fatal error in this code path. It killed `insmod` and tried to carry on.
- In the call trace below, look for the entry ending in `[hello]`. That is your code.

Now try `rmmod hello`. It fails, because `init` never finished and the kernel cannot clean up. Rebooting is the only cure, which is why you use a VM.

Rust still helped: in C, the same mistake would silently read someone else's memory. The kernel way to write it is:

```rust
let value = v.get(i).ok_or(EINVAL)?;
```

## 4. Sleep where you must not

Change the import, and put the rest in `init`:

```rust
use kernel::{new_spinlock, prelude::*};
use pin_init::stack_pin_init;
```

```rust
stack_pin_init!(let lock = new_spinlock!(0));
let guard = lock.lock();
let b = KBox::new(*guard, GFP_KERNEL)?;   // may sleep while holding a spinlock
drop(guard);
pr_info!("{}\n", *b);
```

It compiles, loads and seems to work, but the kernel complains:

```
BUG: sleeping function called from invalid context at include/linux/sched/mm.h:322
in_atomic(): 1, irqs_disabled(): 0, non_block: 0, pid: 47, name: insmod
locks held by insmod/47: 1, on CPU#0:
```

Two lessons: safe Rust does not catch every kernel mistake, and a module that appears to work may still be wrong. The warning exists only because the course kernel turns on `DEBUG_ATOMIC_SLEEP`. Always test with debug options on.

The best fix is to allocate before taking the lock. If you can't, use `GFP_ATOMIC`.

## Checklist for every module

- Builds without warnings, and `make clippy` is quiet
- No `unwrap`, `expect` or unchecked indexing
- Nothing that may sleep while a spinlock is held
- `scripts/run-vm.sh --test` prints `RESULT: PASS`

Next: [Next projects and resources](05-next-steps.md)
