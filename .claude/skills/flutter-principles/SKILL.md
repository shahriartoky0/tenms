---
name: flutter-principles
description: Core engineering principles for this Flutter project — immutability, single responsibility, explicit typed errors, no secrets in source, secure credential storage, environment by entry point, and no shipped fakes. Use when writing or reviewing any code, especially anything touching security or shared state.
---

# Flutter engineering principles (this project)

Non-negotiables for this app. Library-agnostic. When a change conflicts with one of these, stop and
flag it (see `CLAUDE.md` §3).

## When to use / not use
- **Use when:** writing or reviewing any code — especially auth/security, storage, or shared state.
- **Don't use for:** structural placement (that's `flutter-architecture`) or performance tuning
  (that's `flutter-scalability`).

## 1. Correctness & safety
- **Explicit, typed errors:** repositories return `Either<Failure, T>` (wrap with `guard()` from
  `lib/core/error/guard.dart`); exceptions never leak to the UI.
- **Retry only what is retryable:** branch on `ServerFailure.isRetryable` / `isConnectivity`, never on
  message strings.
- **Optimistic writes roll back.** Update the UI first, remember the previous value, and on failure
  restore it and tell the user kindly (friendly text + a Retry action — never a raw error). Applies to
  single-item and bulk writes ("mark all read" rolls back every item it changed).
- **Guard against double submits.** While a write for an id is in flight, ignore repeat taps for that id
  (track in-flight ids in state); disable bulk actions while they run.

> Where live gaps are recorded: this skill states the **rule**. A specific flow that currently
> violates it is *status*, so it belongs in that module's BRD under "Broken / risky"
> (`docs/modules/`), not here — see `authoring-skills` §1.

## 2. Security & configuration
- **No secrets in source or git history** — keys/tokens via build-time config (`--dart-define`), not
  literals. Rotate any key that lands in a commit.
- **Store credentials securely** — the app has no auth today (ADR 0004). If tokens are ever added,
  they go in secure storage (`flutter_secure_storage`), never `shared_preferences` or the local cache.
- **Never log secrets.** Use the injected `Logger` (`lib/core/config/app_logger.dart`, `Level.off` in
  release); the `LoggingInterceptor` redacts `Authorization`. Never raw `print()`.
- **Select environment by entry point / script** — `scripts/switch-to-<env>.sh`, `scripts/run.sh`,
  verified by `scripts/check-env.sh`. URLs live only in `lib/core/config/app_environment.dart`.

## 3. Code-level principles
- **Single responsibility:** one reason to change per class/function; extract when it grows two jobs.
- **Immutability:** prefer immutable models and state; copy-with rather than mutate.
- **Explicit over implicit:** clear names, typed values, no silent fallbacks that mask bad states.
  Validate inputs at the boundary.
- **No fakes on real-looking paths:** don't ship mock data behind a screen that appears live — wire it
  or gate it as "coming soon".
- **Delete dead code:** no committed `.backup` files or large commented-out blocks.

## Review checklist
- [ ] No secrets in source/logs; no credentials in plain storage; env via scripts/entry points.
- [ ] Errors typed at the boundary (`Either` + `guard`).
- [ ] Optimistic writes roll back with a friendly Retry; double submits blocked.
- [ ] Single responsibility; immutable state; no silent fallbacks; no shipped fakes.
