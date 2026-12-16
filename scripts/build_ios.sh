#!/usr/bin/env bash
# Builds a release iOS archive + .ipa for App Store Connect / TestFlight.
# Needs your Apple team set in Xcode (Runner → Signing & Capabilities).
# Output: build/ios/ipa/
source "$(dirname "$0")/_common.sh"
require_keys

"$(dirname "$0")/gen.sh"
$FLUTTER build ipa --release \
  --dart-define-from-file=keys.json \
  --obfuscate --split-debug-info=build/symbols/ios
finish "iOS build ready: build/ios/ipa/"
