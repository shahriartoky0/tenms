# 0001 — Adopt the Claude Team Kit for AI-assisted development

- **Status:** Accepted
- **Date:** 10-Dec-2026
- **Deciders:** ‹Team Lead›; kit authored by K M Rejowan Ahmmed (Technical
  Advisor, Mobile Team, Taghyeer Technologies)

## Context
The team uses Claude and other AI agents with basic prompting: no shared session tracking, no
consistent documentation, and no project-specific skills. With multiple developers, ad-hoc logging
risks merge conflicts and mis-attribution ("who did what?"), and each person's agent re-learns the
codebase from scratch.

## Decision
Adopt the **Claude Team Kit**: per-person session logs (`.claude/sessions/<slug>/`), a gitignored
local identity file (`.claude/identity.local`) surfaced by a SessionStart hook, documentation
conventions (`docs/`), and project skills (`.claude/skills/`). Conventions are captured in `CLAUDE.md`
and mirrored for other agents in `AGENTS.md`.

## Consequences
- **Positive:** conflict-free, attributable history; agents follow house conventions; onboarding is
  "pull and ask your agent to set you up"; knowledge accumulates in the repo.
- **Negative / trade-offs:** a small one-time setup per developer; shared files (skills, CLAUDE.md)
  now go through review.
- **Follow-ups:** Team Lead fills in `project-conventions` and grows the skill set using
  `authoring-skills`; everyone runs the per-developer setup in `SETUP.md`.

## Alternatives considered
- **A single shared session log with `merge=union`** — still produces churn/ordering noise; rejected
  in favor of per-person folders (zero merge surface).
- **Identity from `git config` only** — mis-attributes on shared machines or with a bot git identity;
  rejected in favor of a local file with git config as fallback.
