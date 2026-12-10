#!/usr/bin/env bash
# Switch to an environment, then `flutter run` its entry point.
#   bash scripts/run.sh dev [extra flutter run args, e.g. -d <device>]
source "$(dirname "$0")/_common.sh"

key="${1:-dev}"
shift || true
switch_env "$key"
cd "$REPO_ROOT"
flutter run -t "$(entry_point_for "$key")" "$@"
