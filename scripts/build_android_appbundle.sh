#!/usr/bin/env bash
# Builds a release Android App Bundle (.aab, for the Play Store).
# Output: build/app/outputs/bundle/release/app-release.aab
source "$(dirname "$0")/_common.sh"
require_keys

if [ ! -f android/key.properties ]; then
  echo "⚠️  android/key.properties not found: signing with the DEBUG key (not accepted by the Play Store)."
fi

"$(dirname "$0")/gen.sh"
$FLUTTER build appbundle --release \
  --dart-define-from-file=keys.json \
  --obfuscate --split-debug-info=build/symbols/android
finish "Android appbundle ready: build/app/outputs/bundle/release/app-release.aab"
