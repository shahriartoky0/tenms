#!/usr/bin/env bash
# Point the app at PRODUCTION (Dart + Android + iOS together).
source "$(dirname "$0")/_common.sh"
echo "  ⚠  PRODUCTION — real users, real data. Switch back with scripts/switch-to-dev.sh."
switch_env prod
