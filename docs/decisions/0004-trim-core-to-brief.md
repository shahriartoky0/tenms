# 0004 — Trim `lib/core` to what the Notice 101 brief needs

- **Status:** Accepted
- **Date:** 2026-12-10
- **Deciders:** TaghyeerShahriarToky (Team Lead)

## Context
`lib/core/base/` and `lib/core/utils/` had been overwritten with ~30 files copied from another app
(`package:onesapp/...`, `flutter_bloc`, wallet/WhatsApp/camera/country-code helpers). They did not
compile (237 analyzer errors) and replaced the kit's own `base_remote_datasource.dart` and
`extensions.dart`. Separately, the starter kit ships infrastructure the brief has no use for: the brief
is one screen, mock data only, **no login**, and a fixed list of 12 notices (**no pagination**).

## Decision
1. Delete every foreign file in `core/base/` and `core/utils/`; restore the kit's
   `base_remote_datasource.dart` and `extensions.dart`. `validators.dart` is not restored (no forms).
2. Remove auth: `token_store.dart`, `token_refresh_service.dart`, `interceptors/auth_interceptor.dart`,
   `services/session_expiry_handler.dart`, `app/session_expiry_listener.dart`, the `refreshToken`
   endpoint and the `flutter_secure_storage` dependency. Dio interceptors are now
   platform header → connectivity (offline wait & replay) → logging. *(Logging interceptor later
   replaced by logging in `callApi`, ADR 0008.)*
3. Remove `core/paging/` (and its test); the example feature now loads one page through a
   `FutureProvider` with pull to refresh.
4. Remove unused widgets: `AppTextField`, `AppIconButton`, `AppLoadingIndicator` (the brief wants
   skeletons, not a spinner).
5. Keep: connectivity + `OfflineBanner` (the brief's offline error state), `AppSnackbar` (Retry
   snackbar), `AppButton`, `LocalCache`/Hive (persisted read flags), `error/`, `usecases/`, theme.

## Consequences
- **Positive:** `flutter analyze` clean again; a smaller core that someone assessing the project can
  read end to end ("you must know every file you submit").
- **Negative / trade-offs:** adding a real backend with login later means re-adding the token/refresh
  stack (recoverable from git history, commit `40a4f95`).
- **Follow-ups:** the example feature is still deleted when the notices feature lands (BRD 01 §6).

## Alternatives considered
- **Remove only the foreign files** — rejected: leaves dead auth/paging code the brief never uses.
- **Port some foreign widgets** — rejected: written for another app's design and stack (bloc).
