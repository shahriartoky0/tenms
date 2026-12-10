#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# whoami.sh — resolve the current developer's identity for per-person logging.
#
# Precedence:
#   1) .claude/identity.local            (gitignored — the source of truth)
#   2) git config user.name / user.email (auto-fallback / first-run bootstrap)
#
# Emits shell-safe KEY=VALUE lines the hook can `eval`:
#   DEV_SLUG, DEV_NAME, DEV_EMAIL, IDENTITY_SOURCE  (file | git | none)
#
# Run it directly any time to check who Claude thinks you are:
#   bash .claude/scripts/whoami.sh
# ---------------------------------------------------------------------------
set -uo pipefail

# Resolve paths relative to THIS script, so it works from any CWD and whether or
# not we're inside a git work-tree. Layout: .claude/scripts/whoami.sh → .claude/ is parent.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
CLAUDE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LOCAL_FILE="$CLAUDE_DIR/identity.local"

slugify() {
  # lowercase; keep a-z0-9; collapse everything else to single dashes; trim.
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

DEV_SLUG=""; DEV_NAME=""; DEV_EMAIL=""; IDENTITY_SOURCE="none"

# 1) local identity file wins
if [ -f "$LOCAL_FILE" ]; then
  # shellcheck disable=SC1090
  . "$LOCAL_FILE" 2>/dev/null || true
  IDENTITY_SOURCE="file"
fi

# 2) fall back to git config for anything still empty
[ -z "${DEV_EMAIL:-}" ] && DEV_EMAIL="$(git config user.email 2>/dev/null || true)"
[ -z "${DEV_NAME:-}" ]  && DEV_NAME="$(git config user.name 2>/dev/null || true)"
if [ -z "${DEV_SLUG:-}" ] && [ -n "${DEV_EMAIL:-}" ]; then
  DEV_SLUG="$(slugify "${DEV_EMAIL%@*}")"
fi
if [ "$IDENTITY_SOURCE" = "none" ] && [ -n "${DEV_EMAIL:-}${DEV_NAME:-}" ]; then
  IDENTITY_SOURCE="git"
fi

# shell-safe output (values may contain spaces)
printf 'DEV_SLUG=%q\n'        "${DEV_SLUG:-}"
printf 'DEV_NAME=%q\n'        "${DEV_NAME:-}"
printf 'DEV_EMAIL=%q\n'       "${DEV_EMAIL:-}"
printf 'IDENTITY_SOURCE=%q\n' "${IDENTITY_SOURCE}"
