#!/usr/bin/env bash
# One-time setup for a developer joining the project.
#   bash scripts/setup-dev.sh
set -euo pipefail
cd "$(dirname "$0")/.."

echo "• Flutter: $(flutter --version 2>/dev/null | head -1)"
command -v git >/dev/null || { echo "✗ git not found"; exit 1; }

echo "• flutter pub get"
flutter pub get

echo "• flutter gen-l10n"
flutter gen-l10n

bash scripts/switch-to-dev.sh

# Claude Code team kit identity (gitignored, one per developer).
if [[ ! -f .claude/identity.local ]]; then
  slug="$(git config user.email | sed 's/@.*//' | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_\n-' '-')"
  name="$(git config user.name || true)"
  email="$(git config user.email || true)"
  if [[ -n "$slug" ]]; then
    printf 'DEV_SLUG=%s\nDEV_NAME="%s"\nDEV_EMAIL=%s\n' "$slug" "$name" "$email" > .claude/identity.local
    mkdir -p ".claude/sessions/$slug"
    echo "• created .claude/identity.local (slug: $slug) — edit it if the slug is wrong"
  else
    echo "• set git user.email, or copy .claude/identity.local.example → .claude/identity.local"
  fi
fi

echo "✓ Ready. Run: bash scripts/run.sh dev"
