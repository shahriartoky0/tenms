# Module 01 — Notices (BRD)

- **Owner:** TaghyeerShahriarToky (Team Lead)   **Status:** Not started
- **Code:** `lib/features/notices/` *(to be created)*   **Related ADRs:** `docs/decisions/0003-align-stack-to-assessment-brief.md`
- **Last reviewed:** 2026-12-10 by TaghyeerShahriarToky
- **Source:** `instruction/assessment-brief.pdf`, local, not committed (Goal, Screens, States, UI/UX, Must have, Mock API)

## 1. Business purpose
The whole product: a single-screen notice board. Students see school notices, spot unread ones
instantly, and read them with one tap — the notice expands in place and is marked read at once. A failed
save must roll back kindly so the student never sees a wrong or broken state.

## 2. Scope & key capabilities
**Must have**
- Fetch notices through a repository from a mock API (bundled JSON, 5 s delay).
- List with **All / Unread** filter chips and an **unread count badge**; **pull to refresh**.
- **Optimistic mark-as-read on open** and **Mark all read**, both with rollback if the mock save fails;
  protected against double taps.
- **Tap expands in place** (full text) — no detail screen.
- **Read state survives app restart** (local storage).
- Loading (skeletons), Empty ("No notices yet"; Unread filter → "You're all caught up"), Error
  ("Couldn't load notices" + Retry) states.
- English + Bangla (UI strings and notice content), light + dark.

**Bonus (optional — only after the core is solid)**
- Category filter chips (Exams, Classes, General).
- Swipe to mark read / unread with undo.
- Attachment chip when a notice has a link.

**Out of scope:** authoring notices, real backend, auth, push notifications, a detail route.

## 3. Core user flows
1. **Open screen** → skeletons (5 s) → list, unread first-class; badge shows unread count.
2. **Tap unread notice** → card expands with full text, styling switches to read, badge −1 instantly →
   `POST /notices/{id}/read` → success: persist read flag; **failure: notice turns unread again, badge
   +1, snackbar "Couldn't mark as read" with RETRY** (no raw error).
3. **Mark all read** → every unread item flips, badge → 0 → `POST /notices/read-all` → failure rolls all
   of them back + snackbar Retry.
4. **Unread chip** → only unread; when none → "You're all caught up".
5. **Pull to refresh** → refetch; persisted read flags merged over the response.
6. **Load fails** (debug switch / offline) → error view → Retry reloads.

## 4. Business rules & constraints
- Unread must be obvious **without colour alone** (e.g. bold title + "New" label/dot + full-opacity
  card; read items fade back).
- One in-flight save per notice id; repeated taps while saving are ignored; Mark all read disabled
  while running.
- Rollback restores exactly the pre-tap state (read flag, badge, filter membership).
- Mock API contract (brief): `GET /notices[?filter=unread]` → `{server_time, notices}`;
  `POST /notices/{id}/read` → `{id, is_read:true}`; `POST /notices/read-all` → `{updated}`. Read flags
  held in memory in the mock and persisted locally. No random errors — debug switch fails the next
  load or save once.
- No hard-coded user text; colours/spacing from theme; screens never import `data/`.

## 5. Current state
- **Built & working:** nothing feature-specific. Reusable foundations exist: one Dio
  (`lib/core/network/dio_client.dart`), `BaseRemoteDataSource.callApi` / `parse`, `guard()` +
  `Failure`, `LocalCache` (Hive), theme light/dark, `AppSnackbar`, `OfflineBanner`. Core trimmed to the brief (ADR 0004): no
  auth/token stack, no paging, foreign copied-in files removed; `flutter analyze` clean.
- **Partial / needs rework:** stack migration per ADR 0003 (codegen providers, freezed,
  easy_localization replacing gen-l10n) — see `project-conventions` §10.
- **Broken / risky:** none.
- **Fake / placeholder:** `features/example/` (posts from jsonplaceholder) is the current home route —
  replace with the notices screen.

## 6. What's still needed (prioritized)
- [ ] Add deps (riverpod_annotation/generator, freezed, json_serializable, build_runner,
      easy_localization); wire EasyLocalization; remove gen-l10n.
- [ ] Mock data asset (12 notices, en + bn) + `MockNoticesAdapter` (4 endpoints, in-memory read flags,
      `kMockLatency = 5 s`, fail-next-load/save debug switch).
- [ ] Domain: `Notice` entity (freezed), `NoticesRepository`, use cases (get, mark read, mark all read).
- [ ] Data: model + datasource + repository impl with persisted read flags (`LocalCache`).
- [ ] Presentation: codegen notifier with optimistic updates, rollback, in-flight guard; filter chips,
      badge, expandable card, skeleton / empty / caught-up / error views, pull to refresh, snackbar Retry.
- [ ] Point the router home at the notices screen; retire the example route.
- [ ] en/bn translations, theme palette, light/dark check.
- [ ] Tests: repository (persist/merge), notifier (optimistic + rollback + double tap), mock adapter.
- [ ] README (run, decisions, cuts, next steps, link to `docs/ai-prompts.md`), screenshots, 30 s recording.
- [ ] Bonus, only if time: category chips, swipe with undo, attachment chip.

## 7. Open questions / decisions to make
- Relative time labels ("2 h ago", "Yesterday") vs the sample's time-only `published_at` — see
  `00-product-overview.md` §7.
- Where to expose the debug "fail next" switch (debug-only menu vs long-press on the title).

## 8. Alignment check
Not built yet; the docs, conventions and ADR 0003 now encode the brief, so the build task can start
directly from §6 above.
