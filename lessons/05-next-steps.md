# 5. Next projects and resources

## Projects, in order

Each one adds a single new idea. The sample to study is already in `linux/samples/rust/` unless noted. None needs hardware until project 7.

| # | Build | New idea | Study |
|---|---|---|---|
| 1 | A debugfs file that counts how often it is read | Exposing data, atomics | `rust_debugfs.rs` |
| 2 | `/dev/rot13`: write text, read it back transformed | Device files, user memory, `Mutex`, pinning | `rust_misc_device.rs` |
| 3 | Extend project 2 with an ioctl that selects the cipher | Command numbers, validating untrusted input | same file |
| 4 | A module that logs once a second until unloaded | Work queues, `Arc`, safe shutdown | `linux/rust/kernel/workqueue.rs` |
| 5 | A driver for a fake device | How drivers bind to devices | `rust_driver_faux.rs` |
| 6 | A RAM disk | Block devices, real kernel structure | `linux/drivers/block/rnull/` |
| 7 | A driver for QEMU's `pci-testdev` | PCI, memory-mapped registers | `rust_driver_pci.rs` |

**Start with project 2.** It is the first one that feels like a real driver, and most of what you learn there carries over. Do project 1 first if you want a gentler step.

Projects 6 and 7 need extra kernel options (`CONFIG_BLOCK`; `CONFIG_SAMPLE_RUST_DRIVER_PCI`), and project 7 also needs `-device pci-testdev` added to the QEMU command in `scripts/run-vm.sh`.

### Try a sample first

The course kernel already builds several samples as modules. For example:

```sh
scripts/run-vm.sh build/samples/rust/rust_misc_device.ko
```

Then, in the VM:

```sh
insmod rust_misc_device.ko
echo hello > /dev/rust-misc-device
dmesg | tail
rmmod rust_misc_device
```

Reading the file with a separate `cat` prints nothing, because this sample keeps a separate buffer for each open file. Making the buffer shared is a good first change.

## Reading real drivers

From easiest to hardest, all in `linux/`:

- `drivers/net/phy/ax88796b_rust.rs`: a complete driver in about 130 lines
- `drivers/block/rnull/`: a null block device
- `drivers/cpufreq/rcpufreq_dt.rs`: CPU frequency scaling
- `drivers/android/binder/`: Android's process communication driver
- `drivers/gpu/nova-core/`: the base of a new NVIDIA GPU driver

## Resources

**Keep open while coding**
- [Kernel crate documentation](https://rust.docs.kernel.org/): the API reference
- [Rust section of the kernel docs](https://docs.kernel.org/rust/index.html): setup, coding guidelines, testing. Also in `linux/Documentation/rust/`.
- [Elixir](https://elixir.bootlin.com/linux/latest/source): searchable, cross-linked kernel source

**Rust**
- [The Rust Programming Language](https://doc.rust-lang.org/book/): the standard introduction
- [Rustlings](https://github.com/rust-lang/rustlings): small exercises, if your Rust is rusty
- [Rust Atomics and Locks](https://marabos.nl/atomics/): free online, and the best preparation for concurrency
- [The Rustonomicon](https://doc.rust-lang.org/nomicon/): for when you need `unsafe`

**Kernel concepts** (these use C, but the ideas carry over)
- [Linux Kernel Module Programming Guide](https://sysprog21.github.io/lkmpg/): maintained, and close in scope to this course
- [Linux Device Drivers, 3rd edition](https://lwn.net/Kernel/LDD3/): free. The code is from 2005 and will not compile, but the explanations hold up.
- [Unreliable Guide to Locking](https://docs.kernel.org/kernel-hacking/locking.html): which lock to use when

**Community**
- [Rust for Linux](https://rust-for-linux.com/): project home, with a [contributing guide](https://rust-for-linux.com/contributing)
- [Zulip chat](https://rust-for-linux.zulipchat.com/): the friendliest place to ask questions
- [Mailing list archive](https://lore.kernel.org/rust-for-linux/): where patches are reviewed
- [LWN kernel index](https://lwn.net/Kernel/Index/): clear articles on kernel development

**Tools**
- [virtme-ng](https://github.com/arighi/virtme-ng): boots a test kernel on top of your own filesystem; a step up from `run-vm.sh`
- [Out-of-tree module template](https://github.com/Rust-for-Linux/rust-out-of-tree-module): the official starting point for a separate repository

## Contributing

Good first patches are documentation fixes, missing examples, and small gaps in existing wrappers. Before sending anything, read [Submitting patches](https://docs.kernel.org/process/submitting-patches.html), then run your patch through `scripts/checkpatch.pl` and `make LLVM=1 rustfmtcheck` in `linux/`.

New wrappers generally need a real user in the kernel, so talk to the maintainers before writing a large one.
