# Module BRDs — keep the project aligned to the business

Each module of the app gets a **BRD (Business Requirements Document)** here that answers three things:
**what it should do (business), where it is now (current state), and what's still needed.** Kept
current, these are how the codebase stays aligned to the business goal — and how any agent picks up
the right context before building in a module.

> **Ownership:** the **Team Lead** creates and curates module BRDs (using `_TEMPLATE.md`). Any agent
> **reads** the relevant BRD before working in that module, and **updates the "current state / what's
> needed" sections** when a change lands.

## Files
- `_TEMPLATE.md` — copy this to create a new module BRD: `NN-<module-name>.md`.
- `00-product-overview.md` — the high-level business picture (goal, actors, pillars, module map),
  reconciled against the codebase. **Read this first**; it is the map the rest of these follow.

| BRD | Module | Code | State at last review |
|---|---|---|---|
| `01-notices.md` | Notices (single screen) | `features/notices/` | Planned (not started) |

Add a row per BRD as you create them from `_TEMPLATE.md`.

## How to write a good module BRD
- **Business first, then reality.** State the business purpose and the intended user outcomes, *then*
  honestly record what's built vs. missing vs. broken.
- **"What's needed" is actionable.** List concrete gaps and next steps, prioritized — this is what
  keeps delivery pointed at the goal.
- **Link to code and decisions**, don't mirror them (point to `lib/features/<module>/`, relevant ADRs).
- **Keep it current.** When a module changes, update its "current state / what's needed" in the same
  change. The BRD is a living alignment doc, not a one-time spec.
- **Business goal, not task status churn.** Durable intent + current gaps live here; day-to-day work
  logs live in `.claude/sessions/`.
