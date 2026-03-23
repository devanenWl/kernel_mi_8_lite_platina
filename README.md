# Mi 8 Lite (`platina`) KernelSU-Next + SuSFS workspace

This repository now tracks a **real upstream-driven workflow** for building a Mi 8 Lite kernel from the LineageOS `sdm660` kernel tree, integrating **KernelSU-Next**, applying **SuSFS kernel patches**, and packaging the result with **AnyKernel3**.

It also fetches **`sidex15/susfs4ksu-module`**, which is the userspace KernelSU module that talks to a SuSFS-patched kernel. That module is separate from the kernel patch repository and should not be confused with the kernel-side patch set.

## Upstream layout used by these scripts

- Device tree: `LineageOS/android_device_xiaomi_platina`
- Device common tree: `LineageOS/android_device_xiaomi_sdm660-common`
- Kernel tree: `LineageOS/android_kernel_xiaomi_sdm660`
- Kernel root solution: `KernelSU-Next/KernelSU-Next`
- Default KernelSU-Next branch in `sources.env`: `legacy_susfs`
- Kernel-side SuSFS patches: `Star-Seven/susfs4ksu`
- Userspace SuSFS module: `sidex15/susfs4ksu-module`
- Flashable packaging: `osm0sis/AnyKernel3`

## What changed from the earlier scaffold

The earlier version treated SuSFS as a single repo and copied KernelSU-Next into the kernel tree in a layout that did not match the upstream `drivers/kernelsu -> ../KernelSU-Next/kernel` integration model.

This revision fixes that by:

- fetching the `sdm660-common` device tree in addition to `platina`
- separating **kernel-side SuSFS patches** from **sidex15's userspace module**
- vendoring KernelSU-Next in an upstream-compatible location inside the kernel tree
- wiring `drivers/Makefile`, `drivers/Kconfig`, and `drivers/kernelsu` like the official setup flow
- detecting the kernel version before selecting a SuSFS patch
- explicitly warning when there is no canned SuSFS patch for the detected kernel series

## Quick start

```bash
./scripts/fetch_sources.sh
./scripts/apply_kernelsu_next_susfs.sh
./scripts/build_kernel.sh
./scripts/package_anykernel3.sh
./scripts/package_susfs_module.sh
```

## Workspace contents after fetching

- `workspace/android_kernel_xiaomi_sdm660`
- `workspace/android_device_xiaomi_platina`
- `workspace/android_device_xiaomi_sdm660-common`
- `workspace/KernelSU-Next`
- `workspace/susfs4ksu`
- `workspace/susfs4ksu-module`
- `workspace/AnyKernel3`

## Important device-specific notes

- Mi 8 Lite is still a **legacy non-GKI** target.
- The `lineage-20` `platina` device tree appends `vendor/xiaomi/platina.config` to the kernel config.
- The LineageOS `sdm660` kernel tree exposes `vendor/sdm660-perf_defconfig`, which this repo uses as the base defconfig.
- The currently referenced `lineage-20` kernel tree identifies itself as `4.19.295`, and the public SuSFS branch used here still does **not** ship a canned `50_add_susfs_in_kernel-4.19.patch`. That means a Mi 8 Lite port still likely needs a manual 4.19 backport/adaptation on the kernel side even after the scripted stage.

## Overriding repos with your own forks

Every upstream URL/ref in `sources.env` uses shell defaults, so you can point the workflow at your own forks without editing tracked files. Example:

```bash
KERNEL_REPO=https://github.com/<you>/android_kernel_xiaomi_sdm660.git \
KERNEL_BRANCH=my-platina-branch \
SUSFS_MODULE_REPO=https://github.com/<you>/susfs4ksu-module.git \
./scripts/fetch_sources.sh
```

## Outputs

- Kernel artifact: `out/Image.gz-dtb`
- AnyKernel ZIP: `out/Mi8Lite-KernelSU-Next-SuSFS-platina.zip`
- SuSFS module ZIP: `out/sidex15-susfs4ksu-module-platina.zip`

Read `docs/non-gki-porting.md` before flashing anything to a real phone.
