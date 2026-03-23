#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd git
require_cmd patch
require_cmd python3

[[ -d "$KERNEL_ROOT" ]] || die "Kernel tree not found at $KERNEL_ROOT. Run ./scripts/fetch_sources.sh first."
[[ -d "$WORKSPACE_ROOT/KernelSU-Next" ]] || die "KernelSU-Next mirror not found. Run ./scripts/fetch_sources.sh first."
[[ -d "$SUSFS_ROOT" ]] || die "SuSFS tree not found. Run ./scripts/fetch_sources.sh first."

if [[ ! -d "$KERNELSU_NEXT_ROOT" ]]; then
  msg "Vendoring KernelSU-Next into kernel tree"
  cp -a "$WORKSPACE_ROOT/KernelSU-Next" "$KERNELSU_NEXT_ROOT"
else
  msg "KernelSU already present at $KERNELSU_NEXT_ROOT"
fi

if [[ ! -f "$KERNEL_ROOT/Makefile" ]]; then
  die "Kernel tree looks incomplete: missing Makefile"
fi

if [[ -f "$KERNEL_ROOT/$PLATINA_VENDOR_CONFIG" ]]; then
  msg "Ensuring platina vendor config enables KernelSU and SuSFS"
  python3 "$REPO_ROOT/scripts/merge_config.py" "$KERNEL_ROOT/$PLATINA_VENDOR_CONFIG" \
    CONFIG_KSU=y \
    CONFIG_KSU_SUSFS=y \
    CONFIG_KPROBES=n \
    CONFIG_HAVE_KPROBES=n \
    CONFIG_KPROBE_EVENTS=n
else
  die "Expected platina vendor config not found: $KERNEL_ROOT/$PLATINA_VENDOR_CONFIG"
fi

if [[ -f "$SUSFS_ROOT/kernel_patches/KernelSU/10_enable_susfs_for_ksu.patch" ]]; then
  msg "Applying SuSFS KernelSU enablement patch"
  (cd "$KERNELSU_NEXT_ROOT" && patch -p1 --forward < "$SUSFS_ROOT/kernel_patches/KernelSU/10_enable_susfs_for_ksu.patch") || \
    msg "KernelSU SuSFS patch already applied or requires manual conflict resolution"
else
  msg "SuSFS KernelSU patch not found; skipping automatic KernelSU-side SusFS integration"
fi

KERNEL_SUSFS_PATCH=$(find "$SUSFS_ROOT/kernel_patches" -maxdepth 1 -type f -name '50_add_susfs_in_kernel-4.4.patch' | head -n1 || true)
if [[ -n "$KERNEL_SUSFS_PATCH" ]]; then
  msg "Applying kernel-side SuSFS 4.4 patch"
  (cd "$KERNEL_ROOT" && patch -p1 --forward < "$KERNEL_SUSFS_PATCH") || \
    msg "Kernel-side SuSFS patch already applied or requires manual conflict resolution"
else
  msg "SuSFS 4.4 patch not found; inspect $SUSFS_ROOT/kernel_patches manually"
fi

if compgen -G "$SUSFS_ROOT/kernel_patches/fs/*" > /dev/null; then
  msg "Copying SuSFS fs helper files"
  cp -fv "$SUSFS_ROOT"/kernel_patches/fs/* "$KERNEL_ROOT/fs/"
fi

if compgen -G "$SUSFS_ROOT/kernel_patches/include/linux/*" > /dev/null; then
  msg "Copying SuSFS include/linux helper files"
  cp -fv "$SUSFS_ROOT"/kernel_patches/include/linux/* "$KERNEL_ROOT/include/linux/"
fi

if [[ -f "$REPO_ROOT/patches/non-gki/0001-platina-disable-kprobes-for-KSU-Next.patch" ]]; then
  msg "Applying local non-GKI compatibility patch"
  (cd "$KERNEL_ROOT" && patch -p1 --forward < "$REPO_ROOT/patches/non-gki/0001-platina-disable-kprobes-for-KSU-Next.patch") || \
    msg "Local non-GKI compatibility patch already applied or needs refresh"
fi

if [[ -f "$REPO_ROOT/patches/non-gki/0002-platina-backport-path_umount.patch" ]]; then
  msg "Applying local path_umount backport patch"
  (cd "$KERNEL_ROOT" && patch -p1 --forward < "$REPO_ROOT/patches/non-gki/0002-platina-backport-path_umount.patch") || \
    msg "Local path_umount patch already applied or needs refresh"
fi

msg "KernelSU-Next + SuSFS integration stage completed."
msg "Review docs/non-gki-porting.md before compiling on a real source tree."
