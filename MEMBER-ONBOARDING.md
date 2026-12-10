# Welcome — AI workflow for this repo (2-minute setup)

This repo uses the **Claude Team Kit** — a shared AI workflow so everyone's Claude works the same way,
tracks who did what without conflicts, and follows the project's conventions. It's already set up in
the repo by the Team Lead; **you only need a 2-minute identity step.**

_Created by K M Rejowan Ahmmed — Technical Advisor, Mobile Team, Taghyeer Technologies._

---

## Your setup (once per machine)

1. **Pull the latest** so you have the committed kit (`CLAUDE.md`, `.claude/`, `docs/`).
2. Open **Claude Code** in the repo and paste:

   > **"Set me up as a developer with the team kit — follow the Developer track in BOOTSTRAP.md."**

   Claude will confirm your handle (`DEV_SLUG`), create your local `.claude/identity.local`
   (gitignored — it never gets committed and never conflicts), and record you in `SETUP-STATE.md`.
3. **Restart Claude Code once and approve the SessionStart hook** when prompted. That's it.

Prefer manual? `cp .claude/identity.local.example .claude/identity.local`, set `DEV_SLUG` /
`DEV_NAME` / `DEV_EMAIL` (use the slug your team agreed on), then `bash .claude/scripts/whoami.sh` to verify.

---

## What now happens automatically

- **Per-person session logs.** Your work is logged to `.claude/sessions/<your-slug>/<date>.md`. Because
  it's your own folder, it **never conflicts** with teammates, and the team can see who did what. Only
  repo-changing prompts get logged (not questions).
- **Context on start.** Claude reads your recent logs + recent git history at the start of a session.
- **Project skills.** Claude follows the repo's conventions and architecture skills without you asking.
- **Docs stay in sync.** After a change, Claude updates the affected docs/module BRDs so the repo's
  written knowledge matches the code — you don't have to chase documentation.

## What's expected of the agent (and of you)

When you ask for a feature or task, Claude should **discuss first, offer a plan, ask clarifying
questions, and re-verify** the change doesn't break the project's principles or existing system —
not act blindly. If it starts coding without a plan on something non-trivial, ask it to plan first.

## Good to know these exist
- `CLAUDE.md` — the working agreement (how sessions, tasks, docs, and skills work here). Worth a skim.
- `.claude/skills/` — project + Flutter skills the agent uses.
- `docs/modules/` — each module's BRD (business purpose + current state). Read the one for your area
  before building in it.

That's all — set your identity, approve the hook, and just work normally.
