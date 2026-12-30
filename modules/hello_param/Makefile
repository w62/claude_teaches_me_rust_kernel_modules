# SPDX-License-Identifier: GPL-2.0
# Read twice: once by you (the else branch), once by the kernel's build system.
ifneq ($(KERNELRELEASE),)
obj-m := hello_param.o
else
KDIR ?= $(CURDIR)/../../build

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) LLVM=1 modules

clippy:
	$(MAKE) -C $(KDIR) M=$(CURDIR) LLVM=1 CLIPPY=1 modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) LLVM=1 clean

.PHONY: all clippy clean
endif
