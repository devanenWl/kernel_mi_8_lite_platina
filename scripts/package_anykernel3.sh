#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd cp
require_cmd zip

ARTIFACT="$OUT_ROOT/$BUILD_TARGET"
[[ -f "$ARTIFACT" ]] || die "Kernel artifact missing: $ARTIFACT. Run build_kernel.sh first."
[[ -d "$ANYKERNEL3_ROOT" ]] || die "AnyKernel3 missing at $ANYKERNEL3_ROOT. Run fetch_sources.sh first."

PACKAGE_ROOT="$OUT_ROOT/AnyKernel3-$DEVICE_CODENAME"
rm -rf "$PACKAGE_ROOT"
cp -a "$ANYKERNEL3_ROOT" "$PACKAGE_ROOT"
cp -fv "$ARTIFACT" "$PACKAGE_ROOT/"
cp -fv "$REPO_ROOT/templates/anykernel.sh" "$PACKAGE_ROOT/anykernel.sh"

(
  cd "$PACKAGE_ROOT"
  zip -r9 "$OUT_ROOT/${KERNEL_RELEASE_NAME}-${DEVICE_CODENAME}.zip" . -x '.git*' 'README.md' '*placeholder'
)

msg "AnyKernel3 package created: $OUT_ROOT/${KERNEL_RELEASE_NAME}-${DEVICE_CODENAME}.zip"
