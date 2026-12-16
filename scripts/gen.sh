#!/usr/bin/env bash
# Generates code: localizations (lib/core/l10n/gen) and Riverpod providers (*.g.dart).
# Usage: scripts/gen.sh           one-off build
#        scripts/gen.sh --watch   rebuild on every save
source "$(dirname "$0")/_common.sh"

$FLUTTER gen-l10n
if [ "${1:-}" = "--watch" ]; then
  $DART run build_runner watch
else
  $DART run build_runner build
  finish "Code generated"
fi
