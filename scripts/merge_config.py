#!/usr/bin/env python3
import sys
from pathlib import Path

if len(sys.argv) < 3:
    raise SystemExit("usage: merge_config.py <config-file> KEY=VAL [KEY=VAL ...]")

config_path = Path(sys.argv[1])
updates = dict(arg.split("=", 1) for arg in sys.argv[2:])
lines = config_path.read_text().splitlines()
seen = set()
out = []

for line in lines:
    replaced = False
    for key, value in updates.items():
        if line.startswith(f"{key}=") or line == f"# {key} is not set":
            out.append(f"{key}={value}")
            seen.add(key)
            replaced = True
            break
    if not replaced:
        out.append(line)

for key, value in updates.items():
    if key not in seen:
        out.append(f"{key}={value}")

config_path.write_text("\n".join(out) + "\n")
