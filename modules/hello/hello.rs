// SPDX-License-Identifier: GPL-2.0

//! The smallest useful Rust kernel module: it logs on load and on unload.

use kernel::prelude::*;

module! {
    type: Hello,
    name: "hello",
    authors: ["Course Student"],
    description: "Hello world in Rust",
    license: "GPL",
}

struct Hello;

impl kernel::Module for Hello {
    fn init(_module: &'static ThisModule) -> Result<Self> {
        pr_info!("Hello, world!\n");
        Ok(Hello)
    }
}

impl Drop for Hello {
    fn drop(&mut self) {
        pr_info!("Goodbye, world!\n");
    }
}
