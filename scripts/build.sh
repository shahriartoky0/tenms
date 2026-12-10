#!/usr/bin/env bash
# Switch to an environment, verify it, then build a release artifact.
#   bash scripts/build.sh <env> <apk|appbundle|ios|ipa> [extra flutter build args]
source "$(dirname "$0")/_common.sh"

key="${1:-}"
target="${2:-}"
if [[ -z "$key" || -z "$target" ]]; then
  echo "usage: bash scripts/build.sh <$(env_keys | paste -sd'|' -)> <apk|appbundle|ios|ipa> [args]" >&2
  exit 64
fi
shift 2

switch_env "$key"
bash "$REPO_ROOT/scripts/check-env.sh"
cd "$REPO_ROOT"
flutter build "$target" --release -t "$(entry_point_for "$key")" "$@"
