// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notices screen's state: load, refresh, and optimistic read changes
/// with rollback.
///
/// Every change shows at once. Its save then runs in order behind any earlier
/// save of the same notice (an Undo never waits to show). Each change bumps
/// the notice's version, so a late answer knows whether it is still the
/// latest: a failure rolls back only if nothing newer replaced it, and it rolls
/// back to what the server last confirmed, not to a guess. A repeated tap
/// that asks for what is already shown does nothing.
///
/// Each load starts a new generation. Anything started under an older one —
/// or before the debug error screen took over — is dropped when it answers,
/// so a late save can't bring back a list the screen has moved on from. While
/// the error screen shows, no save starts. A failure is returned only when it
/// visibly rolled something back, so the page never offers Retry for nothing.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// The notices screen's state: load, refresh, and optimistic read changes
/// with rollback.
///
/// Every change shows at once. Its save then runs in order behind any earlier
/// save of the same notice (an Undo never waits to show). Each change bumps
/// the notice's version, so a late answer knows whether it is still the
/// latest: a failure rolls back only if nothing newer replaced it, and it rolls
/// back to what the server last confirmed, not to a guess. A repeated tap
/// that asks for what is already shown does nothing.
///
/// Each load starts a new generation. Anything started under an older one —
/// or before the debug error screen took over — is dropped when it answers,
/// so a late save can't bring back a list the screen has moved on from. While
/// the error screen shows, no save starts. A failure is returned only when it
/// visibly rolled something back, so the page never offers Retry for nothing.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// The notices screen's state: load, refresh, and optimistic read changes
  /// with rollback.
  ///
  /// Every change shows at once. Its save then runs in order behind any earlier
  /// save of the same notice (an Undo never waits to show). Each change bumps
  /// the notice's version, so a late answer knows whether it is still the
  /// latest: a failure rolls back only if nothing newer replaced it, and it rolls
  /// back to what the server last confirmed, not to a guess. A repeated tap
  /// that asks for what is already shown does nothing.
  ///
  /// Each load starts a new generation. Anything started under an older one —
  /// or before the debug error screen took over — is dropped when it answers,
  /// so a late save can't bring back a list the screen has moved on from. While
  /// the error screen shows, no save starts. A failure is returned only when it
  /// visibly rolled something back, so the page never offers Retry for nothing.
  ///
  /// Riverpod's automatic retry is off: a failed load must stay on the error
  /// view until the user taps Retry (brief → Error state).
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noAutoRetry,
        name: r'noticesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'fc202def1dd36f05a139117300be02502b34ffcd';

/// The notices screen's state: load, refresh, and optimistic read changes
/// with rollback.
///
/// Every change shows at once. Its save then runs in order behind any earlier
/// save of the same notice (an Undo never waits to show). Each change bumps
/// the notice's version, so a late answer knows whether it is still the
/// latest: a failure rolls back only if nothing newer replaced it, and it rolls
/// back to what the server last confirmed, not to a guess. A repeated tap
/// that asks for what is already shown does nothing.
///
/// Each load starts a new generation. Anything started under an older one —
/// or before the debug error screen took over — is dropped when it answers,
/// so a late save can't bring back a list the screen has moved on from. While
/// the error screen shows, no save starts. A failure is returned only when it
/// visibly rolled something back, so the page never offers Retry for nothing.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).

abstract class _$NoticesController extends $AsyncNotifier<NoticesState> {
  FutureOr<NoticesState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesState>, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesState>, NoticesState>,
              AsyncValue<NoticesState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
