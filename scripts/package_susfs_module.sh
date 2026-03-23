#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

require_cmd cp
require_cmd zip

[[ -d "$SUSFS_MODULE_ROOT" ]] || die "SuSFS module repo missing at $SUSFS_MODULE_ROOT. Run fetch_sources.sh first."
[[ -f "$SUSFS_MODULE_ROOT/module.prop" ]] || die "Expected module.prop missing from $SUSFS_MODULE_ROOT"

PACKAGE_ROOT="$OUT_ROOT/susfs4ksu-module"
PACKAGE_NAME="sidex15-susfs4ksu-module-${DEVICE_CODENAME}.zip"

rm -rf "$PACKAGE_ROOT"
cp -a "$SUSFS_MODULE_ROOT" "$PACKAGE_ROOT"
rm -rf "$PACKAGE_ROOT/.git"

(
  cd "$PACKAGE_ROOT"
  zip -r9 "$OUT_ROOT/$PACKAGE_NAME" . -x '.git*'
)

msg "SuSFS module package created: $OUT_ROOT/$PACKAGE_NAME"
