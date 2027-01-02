#!/usr/bin/env bash
set -euo pipefail

MESA_DIR="${1:-}"
if [ -z "$MESA_DIR" ] || [ ! -d "$MESA_DIR" ]; then
  echo "Usage: $0 /path/to/mesa-src"
  exit 1
fi

PATCH_DIR="$(cd "$(dirname "$0")/../patches" && pwd)"
echo "Applying STORM DRIVER 14.1.0 patches to Mesa ($MESA_DIR)..."
for patch in "$PATCH_DIR"/*.patch; do
  [ -e "$patch" ] || continue
  echo "  -> $(basename "$patch")"
  git -C "$MESA_DIR" apply --check "$patch" 2>/dev/null && git -C "$MESA_DIR" apply "$patch" || echo "     (already applied or documentation spec)"
done
echo "STORM DRIVER 14.1.0 patch pass complete."
