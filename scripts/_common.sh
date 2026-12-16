#!/usr/bin/env bash
# Shared setup for every script in scripts/. Not meant to be run on its own.
set -euo pipefail

# Always run from the project root, wherever the script was called from.
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Use the Flutter version pinned in .fvmrc when FVM is installed.
if command -v fvm >/dev/null 2>&1; then
  FLUTTER="fvm flutter"
  DART="fvm dart"
else
  FLUTTER="flutter"
  DART="dart"
fi

START_SECONDS=$SECONDS

# Prints how long the script took. Call at the end.
finish() {
  echo ""
  echo "✅ $1 in $((SECONDS - START_SECONDS))s"
}

# Release builds need the third-party keys.
require_keys() {
  if [ ! -f keys.json ]; then
    echo "❌ keys.json not found. Copy keys.example.json to keys.json and fill it in (see README)."
    exit 1
  fi
}
