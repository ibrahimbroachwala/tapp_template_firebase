#!/usr/bin/env bash
# Regenerates launcher icons and the native splash from assets/icon/ (config in pubspec.yaml).
source "$(dirname "$0")/_common.sh"

$DART run flutter_launcher_icons
$DART run flutter_native_splash:create
finish "Icons and splash generated"
