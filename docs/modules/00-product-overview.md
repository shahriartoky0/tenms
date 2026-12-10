# 00 — Product overview: Notice 101 (10MS Notice)

> The high-level business picture every module BRD hangs off. Source of truth for scope is the
> assessment brief, `instruction/assessment-brief.pdf`, local, not committed; this page restates it and keeps it reconciled with the
> codebase.

## 1. Business goal
Give students one calm, scannable place to see their school's notices so nothing important is missed.
Unread notices are obvious at a glance; reading one is a single tap that opens it in place and clears it
from "unread" immediately. Value = students stay informed (exams, classes, fees, holidays) with zero
friction, in Bangla or English.

This is an assessment build: **finishing the core well beats starting everything** (brief, Scope).

## 2. Actors
- **Student** — reads notices, filters to unread, marks one / all as read, switches language and theme.
- **School / notice author** — publishes notices. *Out of scope:* no authoring UI; notices come from a
  mock API.

## 3. Pillars
1. **See what's new** — list with All / Unread chips, unread count badge, unread styling not by colour alone.
2. **Read in place** — tap expands the card with the full text and marks it read optimistically.
3. **Never lose trust** — failed saves roll back kindly (snackbar + Retry); read state survives restarts.
4. **Robust states** — skeleton loading, friendly empty views, error with Retry; pull to refresh.

## 4. Module map
| # | Module | Code | BRD |
|---|---|---|---|
| 01 | Notices (the single screen) | `lib/features/notices/` *(not created yet)* | `01-notices.md` |
| — | Example (starter-kit reference only, not product) | `lib/features/example/` | — |

## 5. Non-functional requirements
- **Platforms:** Android + iOS phone; latest stable Flutter, Dart 3.
- **Data:** mock data only — 12 fictional notices, en + bn; no real backend or API keys.
- **Mock latency:** 5 s (one constant, ADR 0003) so loading is verifiable; a debug switch fails the next
  load or save once — no random errors.
- **Persistence:** read flags in local storage (Hive) — survive restart.
- **i18n / theming:** easy_localization (en/bn), no hard-coded user text; colours + spacing from the
  theme; light and dark mode. Palette `#0891B2 #E6F6FA #0F2530 #E5484D`; all other tokens from the
  Figma file (ADR 0005).
- **Brand:** one logo (`assets/images/app_logo.jpeg`) drives the Android/iOS launcher icon (adaptive
  on Android 8+), the native splash (incl. Android 12 SplashScreen) on teal `#0786A4`, and the in-app
  `AppLogo` (notices header, not-found page).
- **Quality bar:** `flutter analyze` clean, formatted, ≥3 meaningful commits.

## 6. Deliverables (from the brief)
- Git repo, ≥3 meaningful commits; README with how to run, key decisions, what was cut, what's next.
- AI usage log — every prompt, one by one: `docs/ai-prompts.md`.
- Screenshots of every screen on one phone + a 30-second screen recording.

## 7. Open questions
- Brief gives both 5 s and ~0.5 s mock delay → **resolved: 5 s** (ADR 0003).
- `published_at` in the sample data is a time only (`"09:45:00"`) but the wireframe shows "2 h ago /
  Yesterday / Mon" — derive relative labels from `server_time` + a date, or extend the mock data?
  Decide in the notices build.
- The brief says 12 notices but shows 5 samples — the remaining 7 are ours to write (fictional, en + bn).
