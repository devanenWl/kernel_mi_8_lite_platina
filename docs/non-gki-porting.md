# Non-GKI porting notes for Mi 8 Lite (`platina`)

## Why this document exists

Mi 8 Lite uses an old SDM660 non-GKI kernel family. KernelSU-Next supports old kernels, but on a 4.4 tree you should still expect device-specific work before the result is truly bootable.

## Assumptions captured by this repo

- Base kernel tree: `LineageOS/android_kernel_xiaomi_sdm660`
- Device tree: `LineageOS/android_device_xiaomi_platina`
- Device branch baseline: `lineage-20`
- Device-side appended kernel config: `arch/arm64/configs/vendor/xiaomi/platina.config`
- Build target: `Image.gz-dtb`

## Required review items after fetching sources

1. Confirm the base defconfig used by the kernel tree really is `vendor/sdm660-perf_defconfig`.
2. Confirm `arch/arm64/configs/vendor/xiaomi/platina.config` exists and is merged into the final build.
3. Inspect `fs/exec.c`, `fs/open.c`, `fs/read_write.c`, and `fs/stat.c` for the exact hook points expected by your chosen KernelSU-Next revision.
4. Inspect `fs/namespace.c` and backport `path_umount` if not present.
5. Inspect whether KPROBES works reliably on this specific tree; if not, force a manual/non-kprobe path.
6. Re-check whether the SuSFS release tag you selected still ships a `50_add_susfs_in_kernel-4.4.patch` file.

## Suggested working policy for platina

For safety on a 4.4 non-GKI Qualcomm tree:

- start with **kprobes disabled**
- enable `CONFIG_KSU=y`
- enable `CONFIG_KSU_SUSFS=y`
- prefer manual compatibility work over assuming automatic hooks will boot
- verify overlayfs/module features one by one after first boot

## Flashing strategy

Use `AnyKernel3` first for iteration. Only switch to stock `boot.img` repacking if you identify a device-specific packaging issue.
