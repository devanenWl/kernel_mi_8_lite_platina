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

ensure_dir() {
  mkdir -p "$1"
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

fetch_repo() {
  local repo=$1 dest=$2 ref=$3
  mkdir -p "$(dirname -- "$dest")"
  clone_or_update "$repo" "$dest" "$ref"
}

read_kernel_version() {
  local makefile=$1
  awk '
    /^VERSION = / {v=$3}
    /^PATCHLEVEL = / {p=$3}
    /^SUBLEVEL = / {s=$3}
    END {
      if (!v || !p || !s) exit 1
      printf "%s.%s.%s", v, p, s
    }
  ' "$makefile"
}

read_kernel_series() {
  local version=$1
  IFS=. read -r major minor _ <<< "$version"
  printf '%s.%s' "$major" "$minor"
}

ensure_line() {
  local file=$1 needle=$2 line=$3
  grep -Fqx "$needle" "$file" || printf '%s\n' "$line" >> "$file"
}
