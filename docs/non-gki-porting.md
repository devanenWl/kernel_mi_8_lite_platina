# Non-GKI porting notes for Mi 8 Lite (`platina`)

## What the upstream trees say

From the currently referenced `lineage-20` sources:

- the kernel tree contains `arch/arm64/configs/vendor/sdm660-perf_defconfig`
- the device tree `BoardConfig.mk` appends `vendor/xiaomi/platina.config`
- the kernel tree contains `arch/arm64/configs/vendor/xiaomi/platina.config`

That means the default scripted config flow in this repo is:

1. build `vendor/sdm660-perf_defconfig`
2. merge `vendor/xiaomi/platina.config`
3. append KernelSU-Next / SuSFS config toggles

## KernelSU-Next integration model used here

For non-GKI trees this repo now mirrors the official KernelSU-Next setup model instead of copying files arbitrarily:

- vendor `KernelSU-Next` into the kernel root as `KernelSU-Next/`
- add `obj-$(CONFIG_KSU) += kernelsu/` to `drivers/Makefile`
- add `source "drivers/kernelsu/Kconfig"` to `drivers/Kconfig`
- point `drivers/kernelsu` to `../KernelSU-Next/kernel`

This is closer to the upstream `kernel/setup.sh` behavior and makes later rebases much easier.

## SuSFS split you must keep straight

There are two different upstreams involved:

1. `Star-Seven/susfs4ksu`
   - kernel patches
   - helper source files under `kernel_patches/`
2. `sidex15/susfs4ksu-module`
   - flashable KernelSU module / userspace helpers
   - **not** the kernel patch set

If the kernel builds but the userspace helper is missing, fetch/package the sidex15 module separately. If the module flashes but the kernel lacks SuSFS, the module will not provide hiding.

This repo already defaults KernelSU-Next to the `legacy_susfs` branch because it carries in-tree SuSFS support.

## Current risk for Mi 8 Lite

The public SuSFS branch currently used by this repo ships a canned kernel patch for **4.14**, not for **4.19**. For `platina` on the current `lineage-20` base, that means the automation can still do useful setup work, but you should expect at least one manual backport step:

- adapt the SuSFS patch hunks to the 4.19 `sdm660` kernel
- review `fs/namespace.c` / `path_umount`
- re-check whether `CONFIG_KPROBES=n` is required for your selected KernelSU-Next revision
- inspect API drift in `task_struct`, creds, and any Android KABI additions assumed by the patch

## Recommended bring-up order

1. fetch the upstream trees with `./scripts/fetch_sources.sh`
2. apply KernelSU-Next + SuSFS with `./scripts/apply_kernelsu_next_susfs.sh`
3. inspect any failed `patch` hunks manually
4. build the kernel with `./scripts/build_kernel.sh`
5. package with `./scripts/package_anykernel3.sh`
6. package the userspace helper/module with `./scripts/package_susfs_module.sh`
7. flash the kernel ZIP first, then install the sidex15 module from KernelSU Manager

## Flashing policy

Use AnyKernel3 first for iteration, because it keeps the device-specific boot image handling in one place. Only switch to direct boot image repacking when you have a confirmed-working kernel artifact.
