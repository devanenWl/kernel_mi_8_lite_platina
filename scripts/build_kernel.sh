#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd make
[[ -d "$KERNEL_ROOT" ]] || die "Kernel root missing. Run fetch_sources.sh first."
[[ -f "$KERNEL_ROOT/Makefile" ]] || die "Kernel root at $KERNEL_ROOT is invalid."

export ARCH SUBARCH LLVM LLVM_IAS CC CLANG_TRIPLE CROSS_COMPILE CROSS_COMPILE_ARM32

ensure_dir "$OUT_ROOT/kernel"

msg "Building base defconfig: $BASE_DEFCONFIG"
make -C "$KERNEL_ROOT" O="$OUT_ROOT/kernel" "$BASE_DEFCONFIG"

if [[ -f "$KERNEL_ROOT/$PLATINA_VENDOR_CONFIG" ]]; then
  msg "Merging platina vendor config via scripts/kconfig/merge_config.sh if present"
  if [[ -x "$KERNEL_ROOT/scripts/kconfig/merge_config.sh" ]]; then
    "$KERNEL_ROOT/scripts/kconfig/merge_config.sh" -m -O "$OUT_ROOT/kernel" \
      "$OUT_ROOT/kernel/.config" "$KERNEL_ROOT/$PLATINA_VENDOR_CONFIG"
    make -C "$KERNEL_ROOT" O="$OUT_ROOT/kernel" olddefconfig
  else
    msg "merge_config.sh not present; relying on base defconfig only"
  fi
fi

msg "Compiling kernel"
make -C "$KERNEL_ROOT" O="$OUT_ROOT/kernel" -j"$JOBS"

ARTIFACT="$OUT_ROOT/kernel/arch/$ARCH/boot/$BUILD_TARGET"
[[ -f "$ARTIFACT" ]] || die "Expected kernel artifact not found: $ARTIFACT"

cp -fv "$ARTIFACT" "$OUT_ROOT/"
msg "Build complete: $OUT_ROOT/$BUILD_TARGET"
