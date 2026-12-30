// SPDX-License-Identifier: GPL-2.0

//! Hello world with a parameter, owned heap data, and an error path.

use kernel::prelude::*;

module! {
    type: HelloParam,
    name: "hello_param",
    authors: ["Course Student"],
    description: "Hello world with a module parameter",
    license: "GPL",
    params: {
        count: u32 {
            default: 3,
            description: "How many squares to compute (1 to 10)",
        },
    },
}

struct HelloParam {
    squares: KVec<u32>,
}

impl kernel::Module for HelloParam {
    fn init(_module: &'static ThisModule) -> Result<Self> {
        let count = module_parameters::count.value();
        if !(1..=10).contains(&count) {
            pr_err!("count must be 1 to 10, got {}\n", count);
            return Err(EINVAL);
        }

        let mut squares = KVec::new();
        for i in 1..=count {
            squares.push(i * i, GFP_KERNEL)?;
        }
        pr_info!("Hello! Stored {} squares\n", squares.len());
        Ok(Self { squares })
    }
}

impl Drop for HelloParam {
    fn drop(&mut self) {
        pr_info!("Goodbye! My squares were {:?}\n", self.squares);
    }
}
