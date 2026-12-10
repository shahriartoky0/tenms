# BOOTSTRAP — the guided setup flow (read this first)

> **This file is the script the AI agent follows to set up the Claude Team Kit.**
> It is a **multi-step, guided** process — the agent does **one step at a time**, confirms/verifies,
> records progress in `SETUP-STATE.md`, and only then moves on. It never does everything at once.
>
> **Claude Team Kit** was created by **K M Rejowan Ahmmed — Technical Advisor, Mobile Team,
> Taghyeer Technologies.** The project's Team Lead runs the one-time rollout; everyone else follows the
> developer track.

To begin, a user simply pastes into Claude Code (opened in the repo):

> **"Set up the Claude Team Kit — follow BOOTSTRAP.md."**

---

## Instructions to the agent running setup

### Step 0 — Read everything first, then orient the user (do BEFORE asking anything else)

1. **Read the whole kit before acting:** this file, `CLAUDE.md`, `SETUP-STATE.md`,
   `.claude/skills/authoring-skills/SKILL.md`, `.claude/skills/project-conventions/SKILL.md`, the
   three `flutter-*` skills, `docs/README.md`, and `docs/modules/README.md`. Do not start changing
   anything yet.
2. **Introduce the kit** in 2–3 lines: what it does (per-person session logs, living docs, project
   skills), and the credit line above (created by K M Rejowan Ahmmed, Technical Advisor, Mobile Team,
   Taghyeer Technologies).
3. **Ask the one branching question:** *"Are you the Team Lead for this project, or a developer joining it?"*
4. **Preview the flow before doing any work** (this is required — do it before asking for identity):
   tell them **which track** they're on, **how many steps**, **what they'll need**, and **rough time**:
   - **Team Lead track — 8 steps, ~30–45 min** (plus module BRDs that continue afterwards). You'll
     need: repo write access, ability to commit, and ~10 min to review the project conventions the
     agent drafts. It's one step at a time with your verification between steps.
   - **Developer track — 3 steps, ~5 min.** You'll need: your `git config` set, and to approve the
     hook + restart Claude Code once at the end.
5. **Confirm** they're ready to start, then proceed to their track. **After each step, tick it in
   `SETUP-STATE.md`** and briefly say what was done before the next step.

> Golden manners for the whole flow: go **one step at a time**, show what you'll change, get a
> thumbs-up on anything you filled in, and never commit a developer's personal `identity.local`.

---

## Reconcile with an existing setup — MERGE, never clobber

The repo may already have a `CLAUDE.md`, `.claude/settings.json`, skills, `docs/`, an `AGENTS.md`, or
a `.gitignore`. **Never overwrite these blindly.** For every kit file that collides with an existing
one, run this loop and **report what you did**:

1. **Read** the existing file/folder.
2. **Compare** it with the kit's version — what's the same, what's missing, what conflicts.
3. **Merge / improve** — preserve the team's content and intent, fold in the kit's additions, and where
   both cover the same ground reconcile into the better version. Prefer **additive**.
4. **Show** a concise summary (and a diff for text files) of what will change.
5. **Get approval** for anything non-trivial, then apply.
6. **Notify** — state exactly what already existed, and what you merged, kept, or need the TL to decide.

| Existing artifact | How to reconcile |
|---|---|
| `CLAUDE.md` | Keep their project content; add any **missing** kit sections (identity, session-start, operating principles, sync, logging, docs, skills, agreements). Reconcile overlaps; show a diff. Don't drop their rules. |
| `AGENTS.md` | Same additive merge. |
| `.claude/settings.json` | **JSON-merge:** add the `SessionStart` hook into their existing `hooks` — don't remove theirs. If they already run a SessionStart hook, chain ours **alongside** it, don't replace. |
| `.claude/skills/<name>` (same name) | **Don't overwrite.** Read theirs, compare, propose an improved merged skill, apply only after approval. Different names → just add the kit's. |
| `.claude/sessions/` (exists / other format) | Preserve existing logs. Adopt per-person folders going forward; explain any change; never rewrite past logs. |
| `docs/` (exists) | Merge — add missing templates/READMEs; map any existing module docs onto the BRD template instead of duplicating. |
| `.gitignore` | Append only lines **not already present**; never duplicate; then verify with `git check-ignore`. |
| `.claude/scripts/*.sh` (name clash) | Compare and reconcile; don't clobber a script they rely on. |

If a conflict is genuinely ambiguous (their approach diverges from the kit's), **stop and ask** rather
than guessing.

---

## Team-Lead track                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    (8 steps)

Do these **in order**, pausing for verification. Tick each in `SETUP-STATE.md` §A when done.

**T1 — Preconditions & git-tracking**
- Confirm `CLAUDE.md`, `AGENTS.md`, `.claude/`, `docs/` are at the **repo root**. If not, tell the TL
  exactly what to move and stop.
- The starter kit already appended the team-kit block to the END of `.gitignore`. **Verify tracking**
  (no `-v` — see SETUP-STATE.md): `git check-ignore .claude/settings.json` (expect: no output) and
  `git check-ignore .claude/identity.local` (expect: the path). Adjust the rules until both hold.
- `chmod +x .claude/scripts/*.sh`.
- **Reconcile any files that already exist** (`CLAUDE.md`, `AGENTS.md`, `.claude/settings.json`,
  skills, `docs/`, `.gitignore`) using the **"Reconcile with an existing setup"** policy above —
  read, compare, merge additively, show a diff, and report what existed vs. what you merged.
  → **TL verifies.**

**T2 — Team-Lead identity**
- Run `bash .claude/scripts/whoami.sh`, confirm the Team Lead's slug/name/email, create
  `.claude/identity.local`. Re-run to confirm `IDENTITY_SOURCE=file`.

**T3 — Project conventions (confirm against the REAL codebase)**
- The starter kit pre-filled these from the chosen stack (`.kit/kit.yaml`). Inspect the actual repo (folder layout, state management, DI, networking, naming). Fill the ‹…›
  placeholders in `CLAUDE.md` §0 and in `.claude/skills/project-conventions/SKILL.md` concretely.
- Show the TL a diff of both files. → **TL verifies/edits before continuing.**

**T4 — Generic Flutter skills**
- Walk the TL through the three library-agnostic skills (`flutter-architecture`, `flutter-principles`,
  `flutter-scalability`). Tailor any project-specific notes. If the repo already had skills covering
  the same ground, **reconcile per the policy above** (merge/improve, don't duplicate or clobber).
  → **TL verifies.**

**T5 — Module BRDs (business alignment)**
- Open `docs/modules/README.md` and `docs/modules/00-product-overview.md` (high-level BRD, already
  seeded). Confirm/adjust the product goal + module list with the TL.
- Create **one** example module BRD from `docs/modules/_TEMPLATE.md` for a real module — fill its
  business purpose, current state, and **what's still needed** by inspecting the code. → **TL verifies.**
- Explain: the TL creates the remaining module BRDs over time (same template), so the project always
  stays aligned to the business goal. Leave that as ongoing work.

**T6 — Agent operating principles**
- Review `CLAUDE.md` §3 (how agents work here: read logs + git history on start; discuss before
  building; offer a plan; ask clarifying questions; re-verify against principles/guidelines/existing
  system/conflicts; be precise). Adjust wording to the team's taste. → **TL confirms.**

**T7 — Commit the shared files**
- Commit CLAUDE.md, AGENTS.md, docs/, and the force-tracked `.claude/` shared files (settings.json,
  scripts, skills, sessions/README.md, identity.local.example, SETUP-STATE.md) — **but not** any
  `identity.local`. Use a clear message.

**T8 — Verify & announce**
- Restart Claude Code; confirm the **[TEAM KIT — SESSION IDENTITY]** block appears (approve the hook
  when prompted). Tick §A T8. Tell the TL to have each developer paste the setup prompt and follow
  the Developer track.

---

## Developer track (3 steps)

**D1 — Preconditions**
- Confirm the kit is at the repo root and committed. Verify `.gitignore` ignores
  `.claude/identity.local` (`git check-ignore -v .claude/identity.local` should match). If not, stop
  and warn — we must never commit a personal identity file.

**D2 — Identity**
- Run `bash .claude/scripts/whoami.sh`; show the resolved slug. Confirm the DEV_SLUG is the stable
  handle the team agreed on, then create `.claude/identity.local`. Re-run to confirm
  `IDENTITY_SOURCE=file`. Append the developer's row to `SETUP-STATE.md` §B.

**D3 — How to work here + finish**
- Point them to `CLAUDE.md` (esp. §3 operating principles and §4 session logging). Tell them where
  their logs live (`.claude/sessions/<slug>/`). Remind them to **restart Claude Code and approve the
  SessionStart hook** once. Done.

---

## Two things a human must do (the agent cannot)
1. **Place the kit at the repo ROOT** — `CLAUDE.md`/`.claude/` only auto-load from the top of the repo.
2. **Approve the SessionStart hook** on first run — that's what injects the identity block each session.

## Verify anytime (either role)
- Fresh session shows the **[TEAM KIT — SESSION IDENTITY]** block for the right person.
- `bash .claude/scripts/whoami.sh` prints your identity (`IDENTITY_SOURCE=file` once set).
- `SETUP-STATE.md` shows which steps are done.
