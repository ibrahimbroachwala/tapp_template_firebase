#!/usr/bin/env bash
# Full clean: build outputs, packages and generated code. Use when builds act strangely.
# (iOS uses Swift Package Manager, so there are no CocoaPods to reinstall.)
source "$(dirname "$0")/_common.sh"

$FLUTTER clean
$FLUTTER pub get
"$(dirname "$0")/gen.sh"
finish "Cleaned"
