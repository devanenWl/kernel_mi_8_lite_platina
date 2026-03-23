#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd git
ensure_dir "$WORKSPACE_ROOT"
ensure_dir "$OUT_ROOT"

clone_or_update "$KERNEL_REPO" "$KERNEL_ROOT" "$KERNEL_BRANCH"
clone_or_update "$DEVICE_TREE_REPO" "$DEVICE_TREE_ROOT" "$DEVICE_TREE_BRANCH"
clone_or_update "$ANYKERNEL3_REPO" "$ANYKERNEL3_ROOT" "$ANYKERNEL3_BRANCH"
clone_or_update "$KERNELSU_NEXT_REPO" "$WORKSPACE_ROOT/KernelSU-Next" "$KERNELSU_NEXT_BRANCH"
clone_or_update "$SUSFS_REPO" "$SUSFS_ROOT" "$SUSFS_REF"

msg "Sources fetched successfully."
