# AGENTS.md — for any AI coding agent in this repo

This repository uses the **Claude Team Kit**. Any AI agent (Claude Code, Cursor, Windsurf,
Copilot, etc.) working here must follow the same conventions. **`CLAUDE.md` is the full contract;**
this file is the short, tool-agnostic version for agents that read `AGENTS.md`.

## Identity — know who you're acting for
- Each developer has a local, gitignored `.claude/identity.local` with `DEV_SLUG`, `DEV_NAME`,
  `DEV_EMAIL`. It falls back to `git config`. Resolve it before doing attributed work.
- To check the current identity, run: `bash .claude/scripts/whoami.sh`.
- If it's missing, help the developer create it from `.claude/identity.local.example` first.
  (Claude Code does this automatically via a SessionStart hook; other agents should do it on request.)

## Sessions — per-person, conflict-free
- Log work to `.claude/sessions/<DEV_SLUG>/<DD-Mon-YYYY>.md`. **Only your developer's folder.**
- Log a prompt **only if it changed the repo** (edits, new files, decisions, commits). Skip questions.
- Entry format: see `CLAUDE.md` §5; session-start routine: §2.
- Never write to another developer's session folder. Logs are append-only.
- **Also** append *every* user prompt verbatim to `docs/ai-prompts.md` (assessment deliverable — see
  `CLAUDE.md` §8).

## How to work on a task (operating principles)
- Don't act blindly: **discuss first**, restate the request, surface constraints.
- **Offer a plan**; for anything non-trivial, present goal/approach/files/edge-cases/tests before coding.
- **Ask clarifying questions** when ambiguous. Be precise; ground answers in `file:line`.
- **Re-verify** the change doesn't break project principles/conventions, an existing feature, or create
  conflicts — a *new* duplicate source of truth, money as `double` in new code, secrets, or BRD
  misalignment. Pre-existing debt is catalogued in `project-conventions` §10: don't add to it, don't
  re-flag it. If the change might conflict, stop and flag it.
- **Close the loop:** after finishing, update every artifact the change touches — session log, module
  BRD (current state / what's needed), feature docs, ADRs, skills/conventions, and any index/README —
  so the repo's written knowledge matches the code. If a change makes a doc wrong, fix it in the same change.
- Full detail in `CLAUDE.md` §3–§4.

## Documentation
- Module BRDs → `docs/modules/` (business purpose + current state + what's needed). Read the relevant
  one before building in a module; update it when the module changes.
- Non-obvious decisions → an ADR in `docs/decisions/` (template `0000-adr-template.md`).
- Feature knowledge → `docs/features/`. Keep docs current with the code.

## Skills
- Read `.claude/skills/project-conventions/SKILL.md` before writing code.
- Follow `flutter-architecture`, `flutter-principles`, `flutter-scalability` for structure,
  correctness, and performance (library-agnostic, project-specific).
- Use `.claude/skills/authoring-skills/SKILL.md` when adding or improving a skill.

## Working agreements
- Never commit secrets. Change shared files (CLAUDE.md, skills, settings.json, doc templates) via PR.
- Machine-specific settings go in gitignored `*.local` files, never in committed shared files.
