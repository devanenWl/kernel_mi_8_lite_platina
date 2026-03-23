# Mi 8 Lite (`platina`) KernelSU-Next + SusFS builder

This repository turns an empty repo into a reproducible implementation scaffold for building a **KernelSU-Next** kernel with **SuSFS** support for the **Xiaomi Mi 8 Lite (`platina`)**.

## Scope

This repo does **not** vendor the full kernel source by default. Instead, it provides:

- source fetching for the LineageOS `platina` kernel/device trees
- KernelSU-Next integration hooks
- SuSFS patch integration hooks
- a configurable non-GKI compatibility patch stage
- an `AnyKernel3` packaging stage
- documentation for the manual compatibility work that old 4.4 kernels may still require

## Upstream basis

- Device tree: `LineageOS/android_device_xiaomi_platina`
- Kernel tree: `LineageOS/android_kernel_xiaomi_sdm660`
- Packaging: `osm0sis/AnyKernel3`
- Root implementation: `KernelSU-Next/KernelSU-Next`
- SuSFS patches: `Star-Seven/susfs4ksu`

## Expected host environment

A recent Linux distro with:

- `bash`
- `git`
- `curl`
- `patch`
- `zip`
- a working Android/LLVM kernel toolchain

## Quick start

```bash
./scripts/fetch_sources.sh
./scripts/apply_kernelsu_next_susfs.sh
./scripts/build_kernel.sh
./scripts/package_anykernel3.sh
```

## Important reality check

Mi 8 Lite is a **non-GKI Qualcomm SDM660** device using an old kernel family. The automation in this repo gets you to a real implementation baseline, but **successful bootability still depends on the actual kernel tree matching the documented hook assumptions**. See `docs/non-gki-porting.md`.
