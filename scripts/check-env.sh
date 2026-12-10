#!/usr/bin/env bash
# Verifies the active environment is consistent across Dart and native files.
# Exits 1 on a mismatch — use it as a CI gate before release builds.
source "$(dirname "$0")/_common.sh"

fail=0
dart_key="$(sed -n 's/.*AppEnvironment\.\([a-zA-Z0-9_]*\);.*/\1/p' "$ACTIVE_ENV_DART")"
if ! require_env_key "$dart_key" 2>/dev/null; then
  echo "  ✗ active_environment.dart names '$dart_key', which is not in scripts/envs.conf"; fail=1
fi
label="$(env_field "$dart_key" 2)"

android_label="$(sed -n 's/^APP_LABEL=//p' "$REPO_ROOT/android/environment.properties" 2>/dev/null || true)"
[[ "$android_label" == "$label" ]] || { echo "  ✗ android label '$android_label' ≠ '$label' ($dart_key)"; fail=1; }

if [[ -f "$REPO_ROOT/ios/Flutter/Environment.xcconfig" ]]; then
  ios_label="$(sed -n 's/^APP_DISPLAY_NAME = //p' "$REPO_ROOT/ios/Flutter/Environment.xcconfig")"
  [[ "$ios_label" == "$label" ]] || { echo "  ✗ iOS display name '$ios_label' ≠ '$label' ($dart_key)"; fail=1; }
  # Generated.xcconfig is the Flutter tool's own (it sets FLUTTER_TARGET from -t); only the
  # checked-in configs must never set it.
  for cfg in Debug Release Profile Environment; do
    f="$REPO_ROOT/ios/Flutter/$cfg.xcconfig"
    if [[ -f "$f" ]] && grep -qE '^[[:space:]]*FLUTTER_TARGET[[:space:]]*=' "$f"; then
      echo "  ✗ ios/Flutter/$cfg.xcconfig sets FLUTTER_TARGET — it overrides -t and runs the wrong entry point"; fail=1
    fi
  done
fi

if [[ $fail -eq 0 ]]; then echo "  ✓ environment '$dart_key' is consistent"; fi
exit $fail
