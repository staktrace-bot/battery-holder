#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
openscad -o battery_holder.stl battery_holder.scad
python3 tools/binary_stl.py battery_holder.stl
