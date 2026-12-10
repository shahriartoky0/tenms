
# Claude Team Kit

A drop-in kit that turns ad-hoc AI usage into a **disciplined team workflow**: per-person session
tracking, living documentation (incl. per-module BRDs), and project + Flutter skills — set up through
a **guided, multi-step flow** so multiple developers never conflict and you always know **who did what**.

Works with **Claude Code** (hooks + skills) and, via `AGENTS.md`, other AI agents.

_Created by **K M Rejowan Ahmmed — Technical Advisor, Mobile Team, Taghyeer Technologies.**_

---

## Two audiences

- **Team Lead (full kit).** Sets the kit up in the repo via the guided flow, fills in project
  conventions and module BRDs, and commits the shared files. → Start at **`BOOTSTRAP.md`**.
- **Team members (minimal).** Once the TL has set up and committed the repo, members just **pull** and
  do a 2-minute identity step. → They only need **`MEMBER-ONBOARDING.md`** (share that one file with them).

Members don't install anything — the shared kit already lives in the repo they pull. They get their
files only after the TL has set things up properly.

## The guided setup (not one-shot)

Setup is a **multi-step, one-at-a-time** flow driven by `BOOTSTRAP.md`: the agent reads all the
instructions, introduces itself, asks **whether you're the Team Lead or a developer**, previews the
steps + time, then completes each step with your verification, ticking progress in **`SETUP-STATE.md`**.

If the repo already has a `CLAUDE.md`, skills, `.claude/settings.json`, `docs/`, or a `.gitignore`,
the flow **merges into them rather than overwriting** — it reads, compares, improves, and reports what
existed vs. what it merged (see the "Reconcile with an existing setup" policy in `BOOTSTRAP.md`).

- **Team Lead track:** 8 steps (~30–45 min) — preconditions/git-tracking, identity, project
  conventions, Flutter skills, module BRDs, operating principles, commit, verify.
- **Developer track:** 3 steps (~5 min) — preconditions, identity, how-to-work.

## What you get

| Pillar | What it does | How conflicts are avoided |
|--------|--------------|---------------------------|
| **Identity** | Gitignored `.claude/identity.local` per machine (git-config fallback); a SessionStart hook tells Claude who it's acting for. | Local + gitignored → never committed, never conflicts. |
| **Sessions** | Work logged to `.claude/sessions/<slug>/<date>.md`, plus context restore (logs + git history) on start. | One folder per person → zero merge conflicts, automatic attribution. |
| **Operating principles** | Agents discuss first, plan, ask clarifying questions, and re-verify against guidelines/conflicts before/after building. | In `CLAUDE.md` §3 — applies to everyone. |
| **Docs & BRDs** | Per-module BRDs (business + current state + what's needed) keep code aligned to the business; ADRs + feature docs. | Templates; TL curates BRDs. |
| **Skills** | `project-conventions` + library-agnostic `flutter-architecture` / `-principles` / `-scalability`, plus `authoring-skills`. | Shared, reviewed via PR. |

## Two things a human must do (Claude can't)
- **Put the kit at the repo ROOT** — `CLAUDE.md` / `.claude/` only auto-load from the top of the repo.
- **Approve the SessionStart hook** on first run — that's what injects the identity block each session.

Windows: use Git Bash / WSL (scripts are bash).

## Contents

```
BOOTSTRAP.md                  # TEAM LEAD: the guided multi-step setup the agent follows
MEMBER-ONBOARDING.md          # MEMBERS: the 2-minute identity setup (share this file with them)
SETUP-STATE.md                # progress tracker the flow ticks off, step by step
CLAUDE.md                     # working agreement: identity, session-start, operating principles, logging, docs, skills
AGENTS.md                     # same rules, tool-agnostic, for other agents
SETUP.md                      # manual reference (if not using the guided flow)
.gitignore (end block)        # per-dev ignores + FORCE-TRACK rules (works even if .claude/ is ignored)
.claude/
  settings.json               # SessionStart identity hook
  identity.local.example      # → copy to .claude/identity.local (gitignored, per machine)
  scripts/{whoami.sh, session-start.sh}
  sessions/README.md          # per-person logging
  skills/
    project-conventions/  authoring-skills/
    flutter-architecture/  flutter-principles/  flutter-scalability/
    _TEMPLATE/SKILL.md.template   # starter for new skills (suffixed so it doesn't register)
docs/
  README.md
  modules/{README.md, _TEMPLATE.md, 00-product-overview.md}   # per-module BRDs
  decisions/{0000-adr-template.md, 0001-adopt-claude-team-kit.md}
  features/README.md
```

## Requirements
- Claude Code (hook + skills). Other agents get the conventions via `AGENTS.md`.
- `bash` + `git` on each machine (macOS/Linux; Windows via Git Bash/WSL).

**Team Lead:** start with `BOOTSTRAP.md`. **Members:** you'll get `MEMBER-ONBOARDING.md` after setup.
