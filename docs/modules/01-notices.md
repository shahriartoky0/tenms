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
  `Failure`, `LocalCache` (Hive), theme light/dark built from the Figma tokens (ADR 0005: `AppTheme`,
  `AppPalette` via `context.palette`, Lexend/Inter/Noto Bengali bundled), and Figma-styled widgets in
  `lib/core/widgets/` for every element of the screen (header, buttons, filter chips + count badge,
  expandable list card, icon tile, "New" label, attachment chip, skeleton list, empty/error state view,
  Retry toast), `OfflineBanner`. Core trimmed to the brief (ADR 0004): no
  auth/token stack, no paging, foreign copied-in files removed; `flutter analyze` clean.
- **Presentation built (static UI):** `features/notices/presentation/` — `NoticesPage` is the home
  route, built from the Figma frames on the core widgets: header with বাং/EN toggle + Mark all read,
  All/Unread/Exams/Classes/General chips with a Bangla-digit unread badge, expandable cards ("New"
  label + tinted tile; open card keeps full strength), attachment chip (`url_launcher`, toast on
  failure), swipe read/unread with Undo toast, pull to refresh, loading skeleton, empty, caught-up and
  error views. Relative time labels (`NoticeTimeLabel`). en + bn via easy_localization
  (`assets/translations/`). Checked against Figma light/dark renders. Tests: time label, filter,
  page flows (46 tests total pass).
- **Partial / needs rework:** the page runs on **local `State` over sample data** — no providers,
  no optimistic save/rollback, no persistence. Remaining stack migration per ADR 0003 (codegen
  providers, freezed) — see `project-conventions` §10. gen-l10n is gone; `features/example/` deleted.
- **Broken / risky:** none.
- **Fake / placeholder:** `presentation/sample/sample_notices.dart` (12 temporary notices) and the
  `NoticeItem` view model's local mutations — replaced when data/domain land. The debug "fail next
  save" footer from Figma is not built (it is a data-layer switch).

## 6. What's still needed (prioritized)
- [x] Add deps (riverpod_annotation/generator, freezed, json_serializable, build_runner,
      easy_localization, url_launcher); wire EasyLocalization; remove gen-l10n.
- [ ] Mock data asset (12 notices, en + bn) + `MockNoticesAdapter` (4 endpoints, in-memory read flags,
      `kMockLatency = 5 s`, fail-next-load/save debug switch).
- [ ] Domain: `Notice` entity (freezed), `NoticesRepository`, use cases (get, mark read, mark all read).
- [ ] Data: model + datasource + repository impl with persisted read flags (`LocalCache`).
- [x] Presentation widgets: filter chips, badge, expandable card, skeleton / empty / caught-up / error
      views, pull to refresh (static, on sample data).
- [ ] Presentation state: codegen notifier replacing the page's local `State` — optimistic updates,
      rollback with "Couldn't mark as read" + RETRY toast, in-flight guard; delete `sample/`.
- [x] Point the router home at the notices screen; retire the example route.
- [x] Theme palette + type scale from Figma, light and dark (ADR 0005).
- [x] en/bn translations; light/dark check of the built screens against Figma renders.
- [ ] Tests: repository (persist/merge), notifier (optimistic + rollback + double tap), mock adapter.
- [ ] README (run, decisions, cuts, next steps, link to `docs/ai-prompts.md`), screenshots, 30 s recording.
- [x] Bonus UI: category chips, swipe with undo, attachment chip (wire to real state with the notifier).
- [ ] Debug footer "Fail next save" (with the mock adapter).

## 7. Open questions / decisions to make
- ~~Relative time labels vs time-only `published_at`~~ — decided: relative labels ("2 h ago",
  "Yesterday", weekday, then date); the mock data must carry full timestamps.
- Where to expose the debug "fail next" switch (debug-only menu vs long-press on the title).

## 8. Alignment check
Not built yet; the docs, conventions and ADR 0003 now encode the brief, so the build task can start
directly from §6 above.
