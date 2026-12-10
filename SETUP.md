# SETUP — manual reference

> **Prefer the guided flow.** Open Claude Code in the repo and paste
> *"Set up the Claude Team Kit — follow BOOTSTRAP.md."* It walks the setup step by step and tracks
> progress in `SETUP-STATE.md`. This file is the same steps in manual form, for when you want to do
> it by hand or review what the flow does.

## Prerequisites (human-only)
- The kit sits at the **repo root** (`CLAUDE.md`, `AGENTS.md`, `.claude/`, `docs/` at the top).
- You'll **approve the SessionStart hook** the first time Claude Code prompts.
- Windows: run in Git Bash / WSL.

## A. Team Lead — one-time repo setup (manual)
1. **git-tracking:** the team-kit block is already at the end of `.gitignore`. Verify (no `-v`):
   `git check-ignore .claude/settings.json` (no output = tracked) and
   `git check-ignore .claude/identity.local` (prints the path = ignored).
2. **Scripts:** `chmod +x .claude/scripts/*.sh`.
3. **Merge** (if the repo already had them): fold the kit's `SessionStart` hook into any existing
   `.claude/settings.json`; fold the kit's sections into any existing `CLAUDE.md`.
4. **Your identity:** `cp .claude/identity.local.example .claude/identity.local`, fill it, then
   `bash .claude/scripts/whoami.sh` to verify.
5. **Project conventions:** fill the `‹…›` in `CLAUDE.md` §0 and `.claude/skills/project-conventions/SKILL.md`
   from the real codebase (use the `authoring-skills` guide).
6. **Module BRDs:** confirm `docs/modules/00-product-overview.md`; create at least one module BRD from
   `docs/modules/_TEMPLATE.md`.
7. **Commit** shared files (CLAUDE.md, AGENTS.md, docs/, and the force-tracked `.claude/` shared files)
   — **not** any `identity.local`.
8. **Verify:** fresh Claude Code session shows the **[TEAM KIT — SESSION IDENTITY]** block. Then hand
   `MEMBER-ONBOARDING.md` to the team.

## B. Team member — per-machine (manual)
1. Pull the repo (kit already committed by the TL).
2. Confirm `.gitignore` ignores `.claude/identity.local`.
3. `cp .claude/identity.local.example .claude/identity.local`; set `DEV_SLUG` (the team-agreed handle),
   `DEV_NAME`, `DEV_EMAIL`; `bash .claude/scripts/whoami.sh` to verify (`IDENTITY_SOURCE=file`).
4. Restart Claude Code, approve the hook. Done — see `MEMBER-ONBOARDING.md` for how it works.
