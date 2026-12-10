# 10MS Notice — Notice 101

A one-screen notice board where students read school notices in **English and Bangla**. Unread notices
stand out without relying on colour. Tapping a notice opens it in place and marks it read straight away.
If saving fails, the notice goes back to unread and a toast offers **RETRY**.

Built with Flutter against a **mock API**. There is no backend and no login.

- **AI prompt log:** [`docs/ai-prompts.md`](docs/ai-prompts.md). It lists every prompt, in order.
- **Screen recording:** plays below; the file is also at [`appshots/recording.mp4`](appshots/recording.mp4).
- **Screenshots:** below. The full-size images are in [`appshots/screenshots`](appshots/screenshots).

### Screen recording

<!-- Paste the GitHub user-attachments video link on the next line (its own line, nothing else). -->
PASTE_VIDEO_LINK_HERE

### Screenshots

**Light**

| Notices list | Loading (skeletons) | Pull to refresh |
|:---:|:---:|:---:|
| <img src="appshots/screenshots/light/dashboard.png" width="220" alt=""> | <img src="appshots/screenshots/light/loading_state.png" width="220" alt=""> | <img src="appshots/screenshots/light/refresh.png" width="220" alt=""> |
| Unread notices: bold title + "New" | First load, 5 s mock delay | App-logo spinner |

| Error | Bangla |
|:---:|:---:|
| <img src="appshots/screenshots/light/error_state.png" width="220" alt=""> | <img src="appshots/screenshots/light/localization_bn.png" width="220" alt=""> |
| Load failed; Retry | Switched in the app (বাং / EN) |

| Opened in place | Save failed | All caught up |
|:---:|:---:|:---:|
| <img src="appshots/screenshots/light/notice_opened.png" width="220" alt=""> | <img src="appshots/screenshots/light/failed_save.png" width="220" alt=""> | <img src="appshots/screenshots/light/all_caught_up.png" width="220" alt=""> |
| Tap opens and marks read | Rolled back; RETRY toast | Unread filter, none left |

The **Empty** state ("No notices yet") has no screenshot. It shows only when the feed returns zero
notices, and the mock always returns 12. Widget tests cover it.

**Dark**

| Notices list | Error |
|:---:|:---:|
| <img src="appshots/screenshots/dark/dashboard_dark.png" width="220" alt=""> | <img src="appshots/screenshots/dark/error_state_dark.png" width="220" alt=""> |

---

## How to run

Requirements: Flutter stable (built with 3.47 / Dart 3.8+) and an Android or iOS device or emulator.

```bash
flutter pub get
flutter run                      # dev entry point (lib/main.dart)
```

Other environments have their own entry points: `lib/main_stg.dart` and `lib/main_prod.dart`. The
scripts also set the native app name for each one:

```bash
bash scripts/run.sh dev            # or stg / prod; extra args go to `flutter run`
bash scripts/build.sh prod apk     # release build
```

Every environment uses the mock API, so no setup or keys are needed.

**Checks**

```bash
flutter analyze
dart format --set-exit-if-changed lib test
flutter test
```

> Windows: if `flutter test` fails on the space in the folder path, map the folder to a drive letter
> first, e.g. `subst S: "<repo path>"` and run the tests from `S:\`.

Generated code (Riverpod, freezed, json) is committed. Regenerate it with
`dart run build_runner build -d`.

### Trying the failure paths

A small **debug footer** sits at the bottom of the list. It has two switches:

- **Fail next load:** the next pull-to-refresh fails and shows the full error screen. **Retry** loads again.
- **Fail next save:** the next read or unread save fails. The notice rolls back and a toast offers
  **RETRY**.

Each switch fails **once**, then turns itself off. Tap it again to turn it off before it fires. The
switches live in memory only, so an app restart turns both off.

---

## What's in it

| Brief item | Where |
|---|---|
| List, unread vs read (bold title, "New" label, faded read cards; not colour alone) | `features/notices/presentation/widgets/notice_card.dart` |
| Tap opens in place and marks read at once; unread count updates at once | `NoticesController.markRead` (optimistic) |
| Failed save rolls back and offers RETRY; no raw error text | `NoticesController._save`, `NoticesPage._setRead` |
| Mark all read (with rollback) | `NoticesController.markAllRead` |
| Pull to refresh (app-logo spinner), loading skeletons, error view, empty view, "You're all caught up" | `presentation/widgets/` |
| Mock API: `GET /notices`, `POST /notices/{id}/read`, `POST /notices/read-all` through Dio | `data/datasources/mock/mock_notices_adapter.dart`, `assets/mock/notices.json` |
| Read state kept after a restart | `NoticesLocalDataSource` (Hive) |
| English and Bangla, switchable in the app | `assets/translations/{en,bn}.json` |
| Light and dark theme (system, light or dark toggle) | `core/theme/` |
| **Bonus:** category filter chips, swipe to toggle read with UNDO, attachment chip | filter bar, `Dismissible` card, notice body |

Accessibility:

- Text and icons meet AA contrast in both themes.
- Every touch target is 48 dp.
- Screen readers announce each notice as "Unread" or "Read" and offer a mark read / mark unread action.
- When a screen reader is on, toasts with an action stay until the user acts on them.
- The header wraps instead of overflowing on a 320 dp phone with large text.

---

## Key decisions

- **Feature-first, clean layers.** Code lives in `lib/features/notices/{data,domain,presentation,di}`.
  Screens talk only to the `NoticesController`. They never import the data layer. Errors come back as a
  typed `Failure` through `Either`, so nothing throws past the repository.
- **Riverpod with code generation** (`@riverpod NoticesController`) holds the state. get_it provides the
  repository and use cases, and go_router handles routing (one route today). Models use freezed.
- **The mock sits at the HTTP layer.** A Dio `HttpClientAdapter` serves `assets/mock/notices.json` with a
  5 s delay. Everything above it (repository, use cases, controller) is the same code a real backend
  would use. Switching to a real API means setting `useMockApi: false` and a host in `app_environment.dart`.
- **Optimistic updates that stay correct under fast taps.**
  - Every change shows immediately.
  - Saves for the same notice are sent one after another, in order.
  - Each change gets a version number. When a save fails, the notice rolls back only if no newer change
    replaced it, and it rolls back to what the **server last confirmed**, not to a guess. Undo is never
    delayed.
  - A pull-to-refresh never overwrites a notice that is still saving.
  - A load or Retry starts a new generation, so a save that answers late can't change a newer list.
  - A Retry toast appears only when something actually rolled back.
- **Double taps are handled.**
  - A second tap on a card within the double-tap window is ignored.
  - A tap that asks for the state already shown does nothing.
  - Buttons ignore repeat taps for 500 ms.
  - A toast action runs only once.
- **Read state lives on the device.** Read flags are stored locally (Hive) and merged over the feed, so
  they survive a restart. Saves to local storage are queued so two quick saves can't overwrite each other.
- **Skeletons on every launch.** The list itself is not cached, as the brief asks. Only the read flags are.
- **All visible text is translated**, and every colour comes from the theme. No literal strings or colours
  appear in widgets.

## What I cut (and why)

- **`GET /notices?filter=unread`.** The mock supports it, but the Unread chip filters the list already
  loaded. Filtering on the device is instant and doesn't need a 5 s round-trip.
- **The brief's ~0.5 s latency.** The mock waits **5 s** so the skeleton, optimistic updates and rollback
  can be seen and recorded. Change it with `kMockLatency` in `mock_notices_adapter.dart`.
- **Exact seed ids.** The 12 notices include the brief's examples, but they are reordered and renumbered
  (for example, "Class rescheduled" is `n_002`) so the feed reads newest first.
- **An extra `POST /notices/{id}/unread` endpoint.** Swipe-to-unread needs it. The brief only defines
  marking read.
- **The debug footer ships in every build.** Every environment uses the mock API, so reviewers can try
  the failure paths on a release APK.
- **No pagination, auth, or push notifications.** They are out of scope for a 12-notice single screen.

## With more time

- **A real backend.** Let the server own read state, and resolve conflicts by timestamp. Today the
  device's flag always wins.
- **Offline outbox.** Queue saves made offline and send them on reconnect, instead of rolling back.
- **Pagination and caching** of the feed for long notice histories (stale-while-revalidate).
- **Golden tests** for each screen in both themes and both languages, plus integration tests on a device.
- **Smaller image assets.** The category icons are 1024 px JPEGs; 256 px WebP files with transparency
  would do.
- **Deep links** to a single notice, using the router that is already in place.

---

## Download the APK

Every push or merged PR into `master` builds a release APK through GitHub Actions
(`.github/workflows/release-apk.yml`) and publishes it as a GitHub Release.

- **Latest build:** <https://github.com/shahriartoky0/tenms/releases/latest>
- The APK is signed with the debug key. Sideload it; it is not ready for the Play Store.
