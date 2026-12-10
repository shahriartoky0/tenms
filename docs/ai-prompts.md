# AI prompt log

Every prompt given to an AI coding agent on this project, **one by one, verbatim, oldest first** — an
assessment deliverable (brief → Deliverables). Append-only; see `CLAUDE.md` §8. Choices made in the
agent's multiple-choice questions are recorded under the prompt they belong to.

Tool: Claude Code (Claude Opus 5.5). Developer: TaghyeerShahriarToky (`shahriartoky555`).

---

## 10-Dec-2026 — Session 1: Claude Team Kit setup

### 1
> Set up the Claude Team Kit — follow BOOTSTRAP.md.

- Answer to "Team Lead or developer?": **Team Lead**.

### 2
> yes, go to T2

- Answer to "Identity values?": **Use as-is** (`shahriartoky555`, from git config).

### 3
> yes, go to T3 — draft it from the code

### 4
> follow the @"docs/Assessment Brief (1).pdf" and finish the project setup

- Scope: **Kit rollout only** (app build is a separate task).
- Stack conflict: **Follow the brief** (riverpod_annotation codegen, freezed, easy_localization).
- Mock delay: **5 s, one constant**.
- Plan approved (finish T3–T8 aligned to the brief).

### 5
> restarted, identity block shows file — tick T8

### 6
> Remove any unncessary files and keep the instruction in gitignore as this is an assessment to be submitted

- Kit / AI-tooling files: **Untrack + gitignore** (kept on disk).
- docs/: **Keep, drop templates**.
- Unused starter code: **Remove while building notices**.
- Plan approved.

### 7
> Fix the core , remove the unnecessary widgets that are not needed on the project follwoing (@instruction/assessment)

- Scope: **Foreign files + unused kit** (remove copied-in onesapp files and the auth/paging/unused
  widgets the brief doesn't need).
- Plan approved.
