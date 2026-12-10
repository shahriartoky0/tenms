#!/usr/bin/env bash
# Point the app at the STAGING environment (Dart + Android + iOS together).
source "$(dirname "$0")/_common.sh"
switch_env stg
