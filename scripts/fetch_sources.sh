#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd git
ensure_dir "$WORKSPACE_ROOT"
ensure_dir "$OUT_ROOT"

fetch_repo "$KERNEL_REPO" "$KERNEL_ROOT" "$KERNEL_BRANCH"
fetch_repo "$DEVICE_TREE_REPO" "$DEVICE_TREE_ROOT" "$DEVICE_TREE_BRANCH"
fetch_repo "$DEVICE_COMMON_REPO" "$DEVICE_COMMON_ROOT" "$DEVICE_COMMON_BRANCH"
fetch_repo "$ANYKERNEL3_REPO" "$ANYKERNEL3_ROOT" "$ANYKERNEL3_BRANCH"
fetch_repo "$KERNELSU_NEXT_REPO" "$KERNELSU_NEXT_MIRROR_ROOT" "$KERNELSU_NEXT_BRANCH"
fetch_repo "$SUSFS_KERNEL_REPO" "$SUSFS_KERNEL_ROOT" "$SUSFS_KERNEL_REF"
fetch_repo "$SUSFS_MODULE_REPO" "$SUSFS_MODULE_ROOT" "$SUSFS_MODULE_REF"

msg "Fetched kernel source, device trees, KernelSU-Next, SuSFS kernel patches, SuSFS module, and AnyKernel3."
