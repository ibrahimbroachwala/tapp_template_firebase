#!/usr/bin/env bash
# Builds a release Android APK (for testing / sideloading).
# Output: build/app/outputs/flutter-apk/app-release.apk
source "$(dirname "$0")/_common.sh"
require_keys

if [ ! -f android/key.properties ]; then
  echo "⚠️  android/key.properties not found: signing with the DEBUG key (not accepted by the Play Store)."
fi

"$(dirname "$0")/gen.sh"
$FLUTTER build apk --release \
  --dart-define-from-file=keys.json \
  --obfuscate --split-debug-info=build/symbols/android
finish "Android apk ready: build/app/outputs/flutter-apk/app-release.apk"
