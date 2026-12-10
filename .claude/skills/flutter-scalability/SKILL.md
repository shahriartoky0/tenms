---
name: flutter-scalability
description: Library-agnostic scalability and performance patterns for this Flutter project — minimizing rebuilds, lazy loading and pagination, cache-first + offline outbox, one resilient real-time channel, and modular growth. Use when building list/data-heavy screens, real-time or offline features, or when diagnosing jank, memory, or growth/maintainability concerns.
---

# Flutter scalability & performance (this project)

How to keep the app fast and maintainable as data, features, and the team grow. Library-agnostic
patterns; concrete library choices live in `project-conventions`.

## When to use / not use
- **Use when:** building data-heavy or real-time/offline screens, tackling jank/memory, or planning
  how a feature grows.
- **Don't use for:** structural layering (`flutter-architecture`) or correctness/security
  (`flutter-principles`).

## 1. Rendering performance
- **Rebuild the smallest subtree.** Scope state listeners tightly; split widgets so only what changed
  rebuilds. Don't rebuild a whole page for one field.
- Use `const` constructors wherever possible; give list items stable keys.
- Keep `build()` cheap — no I/O, heavy computation, or allocation in build. Precompute; memoize.
- Long/among-many lists: **lazy** builders (viewport-only), never build everything up front.

## 2. Data loading & memory
- **Paginate** large collections (cursor/offset); load on demand, show skeletons, and cancel
  in-flight work on dispose.
- **Use the shared paging stack** for paged lists — `lib/core/paging/` (`paging_state.dart`,
  `paging_notifier.dart`, `paging_list_view.dart`). Don't hand-roll another scroll-listener +
  page-counter. (A small fixed list, like the 12 notices, doesn't need paging.)
- Loading placeholders are **skeletons** shaped like the real rows (the brief requires them); build
  them from theme colours and reuse one skeleton widget across screens.
- Dispose controllers, streams, and subscriptions; avoid retaining large objects/images. Cap image
  cache and downscale to display size.
- **Provide state lazily** at the route/subtree that needs it — don't eagerly construct every
  feature's state at app startup.

## 3. Caching & offline (cache-first + outbox)
- **Reads are cache-first:** serve cached data immediately, then refresh from network and reconcile.
- **Writes go through an outbox:** queue safe writes locally and flush on reconnect; keep offline v1
  lean (read-only views + a simple write queue), defer rich conflict resolution.
- React to connectivity changes; never block the UI on a dead network — degrade gracefully.

**In this project:**
- Caching is **Hive CE** behind `LocalCache` (`lib/core/storage/`). The reference pattern is
  `features/example/data/repositories/post_repository_impl.dart`: network first, cache page 1, serve
  the cache on a connectivity failure.
- **Cache keys include the page number and the filter.** Never mix pages or filters under one key —
  that's how stale/duplicated lists appear.
- Connectivity goes through the one `ConnectivityService` (`lib/core/network/connectivity_service.dart`)
  and `ConnectivityInterceptor`; don't add a second connectivity listener.
- If remote images are added, use one caching image package app-wide; don't hand-roll caching.
- There is **no write outbox yet**; writes are online-only. Building one is a real project, not a
  drive-by — propose it rather than half-adding it.

## 4. Real-time (one resilient channel)
- **One socket manager** for the app, with **reconnect + backoff**, **message dedup by id**, and
  **app-lifecycle handling** (pause/resume). Don't open per-screen sockets, and don't let closing one
  screen tear down a shared connection used by others.
- Treat the stream as unreliable: buffer, dedup, and resync on reconnect.

**In this project:**
- No realtime channel yet. Add one with `create_app add socket` — it gives you a single
  `SocketService` in `lib/core/services/socket/`; don't hand-roll a per-feature socket.
- Offline: the `ConnectivityInterceptor` holds and replays idempotent requests when the network
  returns; repositories serve cached data on `ServerFailure.isConnectivity` (see
  `features/example/data/repositories/post_repository_impl.dart`).

## 5. Modular growth (scale the codebase & team)
- Keep features **independent** (see `flutter-architecture`) so teams work in parallel without
  collisions; cross-feature contact is via `core`/domain interfaces only.
- Prefer many small, focused units over god-files; extract shared UI/logic into `core`.
- **Observe production:** crash reporting on, key funnels (e.g. notice opened → marked read, save
  failures/rollbacks) instrumented, structured logs — you can't scale what you can't see.

## Review checklist
- [ ] Minimal rebuild scope; `const` used; no work in `build()`.
- [ ] Large lists lazy + paginated; resources disposed; state provided lazily.
- [ ] Reads cache-first; writes via outbox; connectivity handled.
- [ ] One socket manager with reconnect + dedup + lifecycle handling.
- [ ] Features stay independent; production is observable (crash + key metrics).
