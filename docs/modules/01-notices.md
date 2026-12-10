# Module 01 — Notices (BRD)

- **Owner:** TaghyeerShahriarToky (Team Lead)   **Status:** Core built (data + domain + state wired)
- **Code:** `lib/features/notices/`   **Related ADRs:** `docs/decisions/0003-align-stack-to-assessment-brief.md`, `0006-notices-data-layer-and-mock-api.md`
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
- **Built & working (end to end):**
  - **Mock API** `data/datasources/mock/mock_notices_adapter.dart` — Dio adapter on the ONE Dio,
    `assets/mock/notices.json` (12 notices, en + bn, full timestamps rebased to "now" on first load),
    `kMockLatency = 5 s`, in-memory read flags, the brief's 4 calls + `POST /notices/{id}/unread`,
    offline → immediate connection error, `MockFailureSwitch` (core) fails the next load / save once.
  - **Domain** — freezed `Notice`, `NoticeFeed`, `NoticeCategory`; `NoticesRepository`; use cases
    `GetNotices`, `MarkNoticeRead`, `MarkNoticeUnread`, `MarkAllNoticesRead`.
  - **Data** — freezed/json `NoticeModel`, `NoticeFeedModel`; `NoticesRemoteDataSource`
    (`callApi`/`parse`, no reconnect replay); `NoticesLocalDataSource` (`notices.read_state` in
    `LocalCache`); `NoticesRepositoryImpl` (`guard`, device state wins over the server, confirmed saves
    persisted). DI in `di/dependencies.dart`.
  - **State** — `@riverpod NoticesController` (auto-retry off): optimistic mark read / unread / all,
    exact rollback, double-tap guard (one request per notice in flight; Undo waits for it), refresh
    that keeps the list. `NoticesPage` is a `ConsumerStatefulWidget` holding only filter + open card.
  - **UI** — header with logo, বাং/EN, Mark all read (disabled while saving); All/Unread/category chips
    with unread badge; expand in place; "Couldn't mark as read · RETRY" rollback toast (card closes);
    swipe read/unread with Undo; attachment chip; accessibility (bold unread titles + "New", AA contrast via `primaryText`/`primaryFill`, 48 dp hit areas, screen-reader read state + Mark read/unread actions, persistent toast actions, language toggle on every state — ADR 0009); pull to refresh with the app-logo loader (ring draws with the pull, then spins; logo breathes; haptic at the trigger; still under reduced motion); skeleton / empty / caught-up / error
    + Retry; debug footer (Fail next load / Fail next save) in every environment.
  - **Environments** — dev/stg/prod all `useMockApi: true` with `.invalid` placeholder hosts (ADR 0006).
  - **Tests** (78 total pass): mock adapter contract on a real Dio, model mapping, repository merge /
    persist, controller (optimistic, rollback, double tap, undo-while-saving, mark all), page flows.
- **Partial / needs rework:** none known. Not yet checked on a physical device or emulator.
- **Broken / risky:** Undo on a notice whose save is still in flight shows only after that save settles
  (up to 5 s with the mock latency).
- **Fake / placeholder:** the mock API itself (by design, brief: mock data only).

- **Seeing the flow (mock API):** launch → skeleton ~5 s (`kMockLatency`) → 12 seed notices, 5
  unread. Debug footer (one-shot, per the brief; in memory, so a restart turns both off; tap again to
  turn off before it fires): *Fail next load* then pull to refresh → the full error view, and Retry
  reloads (a real refresh failure, e.g. offline, keeps the list with a "Couldn't refresh" toast);
  *Fail next save* then open an unread card rolls it back after ~5 s with the RETRY toast. A switch is
  used up when the answer arrives (after the delay), so the button stays filled while loading and
  turning it off during the wait cancels the failure.
- **Showing a notice as unread again:** swipe a card left/right to mark it read/unread (Undo in the
  toast) — the brief's bonus. There is no reset: read state survives a restart, as the brief requires. The seed
  `assets/mock/notices.json` must stay declared in `pubspec.yaml` (`mock_seed_asset_test` guards it).

## 6. What's still needed (prioritized)
- [x] Add deps; wire EasyLocalization; remove gen-l10n.
- [x] Mock data asset (12 notices, en + bn) + `MockNoticesAdapter` (+ fail-next debug switch).
- [x] Domain: `Notice` entity (freezed), `NoticesRepository`, use cases.
- [x] Data: models + datasources + repository impl with persisted read flags (`LocalCache`).
- [x] Presentation widgets (filters, badge, card, skeleton / empty / caught-up / error, pull to refresh).
- [x] Presentation state: codegen notifier — optimistic updates, rollback + RETRY toast, in-flight guard;
      `sample/` deleted.
- [x] Router home → notices; theme from Figma; en/bn translations.
- [x] Theme toggle in the header (system → light → dark, saved); 3-D illustrations dimmed in dark mode.
- [x] Tests: repository, notifier, mock adapter, page flows.
- [x] Bonus: category chips, swipe with undo, attachment chip — on real state.
- [x] Debug footer "Fail next load / save".
- [ ] Run on a device: verify 5 s skeleton, rollback, offline error + Retry, restart keeps read state.
- [x] README (run, decisions, cuts, next steps, link to `docs/ai-prompts.md`).
- [x] Review #2 fixes: load generations (late saves can't touch the error screen or a newer load), no
  Retry toast when nothing rolled back, card double-tap guard, one-shot toast actions, header wraps on
  narrow phones / large text, `package:clock` debounce (fake time in tests).
- [ ] Screenshots of all 7 states (light + dark) and the 30 s recording (`appshots/recording.mp4`).
- [ ] Git: untrack local-only files, commit, merge `improvements` into `master`.

## 7. Open questions / decisions to make
- ~~Relative time labels vs time-only `published_at`~~ — decided: relative labels ("2 h ago",
  "Yesterday", weekday, then date); the mock data must carry full timestamps.
- ~~Where to expose the debug "fail next" switch~~ — decided: a footer on the screen, in every
  environment while the mock API is on (ADR 0006).

## 8. Alignment check
Every Must have in the brief is implemented and unit/widget tested; remaining work is device
verification and the submission deliverables (README, screenshots, recording).
