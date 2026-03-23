#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=/dev/null
source "$REPO_ROOT/sources.env"

msg() {
  printf '[*] %s\n' "$*"
}

die() {
  printf '[!] %s\n' "$*" >&2
  exit 1
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

clone_or_update() {
  local repo=$1 dest=$2 ref=$3
  if [[ -d "$dest/.git" ]]; then
    msg "Updating $(basename "$dest")"
    git -C "$dest" fetch --depth=1 origin "$ref"
    git -C "$dest" checkout -f FETCH_HEAD
  else
    msg "Cloning $repo -> $dest ($ref)"
    git clone --depth=1 --branch "$ref" "$repo" "$dest"
  fi
}

ensure_dir() {
  mkdir -p "$1"
}
