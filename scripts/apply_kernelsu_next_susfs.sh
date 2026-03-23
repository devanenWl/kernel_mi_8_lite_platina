#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd git
require_cmd patch
require_cmd python3
require_cmd rsync
require_cmd rg

[[ -f "$KERNEL_ROOT/Makefile" ]] || die "Kernel tree not found at $KERNEL_ROOT. Run ./scripts/fetch_sources.sh first."
[[ -d "$KERNELSU_NEXT_MIRROR_ROOT" ]] || die "KernelSU-Next mirror not found. Run ./scripts/fetch_sources.sh first."
[[ -d "$SUSFS_KERNEL_ROOT" ]] || die "SuSFS kernel patch repo not found. Run ./scripts/fetch_sources.sh first."

KERNEL_VERSION=$(read_kernel_version "$KERNEL_ROOT/Makefile")
KERNEL_SERIES=$(read_kernel_series "$KERNEL_VERSION")
msg "Detected kernel version: $KERNEL_VERSION (series $KERNEL_SERIES)"

if [[ ! -d "$KERNELSU_NEXT_ROOT/.git" ]]; then
  msg "Vendoring KernelSU-Next into kernel tree"
  git clone --depth=1 --branch "$KERNELSU_NEXT_BRANCH" "$KERNELSU_NEXT_REPO" "$KERNELSU_NEXT_ROOT"
else
  msg "Updating vendored KernelSU-Next"
  git -C "$KERNELSU_NEXT_ROOT" fetch --depth=1 origin "$KERNELSU_NEXT_BRANCH"
  git -C "$KERNELSU_NEXT_ROOT" checkout -f FETCH_HEAD
fi

ensure_line "$KERNEL_ROOT/drivers/Makefile" 'obj-$(CONFIG_KSU) += kernelsu/' 'obj-$(CONFIG_KSU) += kernelsu/'
if ! grep -Fq 'source "drivers/kernelsu/Kconfig"' "$KERNEL_ROOT/drivers/Kconfig"; then
  sed -i '/^endmenu$/i source "drivers/kernelsu/Kconfig"' "$KERNEL_ROOT/drivers/Kconfig"
fi
ln -sfn ../KernelSU-Next/kernel "$KERNEL_ROOT/drivers/kernelsu"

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

KSU_PATCH="$SUSFS_KERNEL_ROOT/kernel_patches/KernelSU/10_enable_susfs_for_ksu.patch"
if rg -q 'CONFIG_KSU_SUSFS|susfs' "$KERNELSU_NEXT_ROOT/kernel"; then
  msg "KernelSU-Next branch $KERNELSU_NEXT_BRANCH already carries SuSFS support; skipping KernelSU-side patch"
elif [[ -f "$KSU_PATCH" ]]; then
  msg "Applying SuSFS patch to KernelSU-Next"
  (cd "$KERNELSU_NEXT_ROOT" && patch --batch -p1 --forward < "$KSU_PATCH") || \
    msg "KernelSU SuSFS patch did not apply cleanly; try KERNELSU_NEXT_BRANCH=$KERNELSU_NEXT_LEGACY_BRANCH"
else
  msg "Missing $KSU_PATCH"
fi

KERNEL_PATCH="$SUSFS_KERNEL_ROOT/kernel_patches/50_add_susfs_in_kernel-$KERNEL_SERIES.patch"
if [[ -f "$KERNEL_PATCH" ]]; then
  msg "Applying kernel-side SuSFS patch for $KERNEL_SERIES"
  (cd "$KERNEL_ROOT" && patch --batch -p1 --forward < "$KERNEL_PATCH") || \
    msg "Kernel-side SuSFS patch did not apply cleanly; manual backport is required"
else
  msg "No canned SuSFS patch for kernel $KERNEL_SERIES in $SUSFS_KERNEL_ROOT; manual backport required"
fi

if [[ -d "$SUSFS_KERNEL_ROOT/kernel_patches/fs" ]]; then
  rsync -av "$SUSFS_KERNEL_ROOT/kernel_patches/fs/" "$KERNEL_ROOT/fs/"
fi

if [[ -d "$SUSFS_KERNEL_ROOT/kernel_patches/include/linux" ]]; then
  rsync -av "$SUSFS_KERNEL_ROOT/kernel_patches/include/linux/" "$KERNEL_ROOT/include/linux/"
fi

for local_patch in \
  "$REPO_ROOT/patches/non-gki/0001-platina-disable-kprobes-for-KSU-Next.patch" \
  "$REPO_ROOT/patches/non-gki/0002-platina-backport-path_umount.patch"
do
  if [[ -f "$local_patch" ]]; then
    if head -n 1 "$local_patch" | grep -Eq '^(diff --git|--- )'; then
      msg "Applying local compatibility patch $(basename "$local_patch")"
      (cd "$KERNEL_ROOT" && patch --batch -p1 --forward < "$local_patch") || \
        msg "$(basename "$local_patch") did not apply cleanly"
    else
      msg "Skipping placeholder patch $(basename "$local_patch"); refresh it against the fetched kernel tree before use"
    fi
  fi
done

msg "KernelSU-Next + SuSFS kernel integration stage completed."
msg "Userspace helper/module source is available at $SUSFS_MODULE_ROOT."
