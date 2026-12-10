# Session logs

Per-developer work logs. Committed, so the team has a shared, attributable history of what changed
and why — **without merge conflicts.**

## Layout

```
.claude/sessions/
  <dev-slug>/            # one folder per developer (from their .claude/identity.local)
    07-Aug-2026.md       # one file per day
    08-Aug-2026.md
  <another-dev-slug>/
    07-Aug-2026.md
```

## Why per-person folders?
Two developers are never editing the same file, so git never has to merge session logs. Attribution
is automatic — the folder **is** the person. Your slug comes from `.claude/identity.local` (gitignored),
so setting your identity can't conflict either.

## What gets logged
Only prompts that **change the repo** (edits, new files, decisions, commits). Pure questions and
status checks are skipped. See `CLAUDE.md` §5 for the full rule and the entry format.

## Rules
- Write only to **your own** `<dev-slug>/` folder — never another developer's.
- Logs are **append-only**: add entries, don't rewrite past ones.
- If your identity isn't set yet, do that first (`SETUP.md`) — don't log as `unknown`.

## Entry format
```markdown
# Session log — 07-Aug-2026 — Jane Dev     ← header, once per file

---

### 14:32
**Prompt:** Add retry/backoff to the order list

**Done:**
- Added exponential backoff to lib/features/orders/data/order_repository_impl.dart
- New ADR docs/decisions/0003-order-retry-policy.md
- Follow-up: add a jitter cap (opened as TODO)
```
