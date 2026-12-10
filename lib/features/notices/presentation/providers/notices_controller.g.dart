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
/// Saves are optimistic — the list changes at once, then the save runs; if it
/// fails, exactly the notices it changed go back and the [Failure] is
/// returned so the page can offer Retry. A repeated tap while a notice is
/// saving is ignored; an opposite change (e.g. Undo) waits for it first.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// The notices screen's state: load, refresh, and optimistic read changes
/// with rollback.
///
/// Saves are optimistic — the list changes at once, then the save runs; if it
/// fails, exactly the notices it changed go back and the [Failure] is
/// returned so the page can offer Retry. A repeated tap while a notice is
/// saving is ignored; an opposite change (e.g. Undo) waits for it first.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// The notices screen's state: load, refresh, and optimistic read changes
  /// with rollback.
  ///
  /// Saves are optimistic — the list changes at once, then the save runs; if it
  /// fails, exactly the notices it changed go back and the [Failure] is
  /// returned so the page can offer Retry. A repeated tap while a notice is
  /// saving is ignored; an opposite change (e.g. Undo) waits for it first.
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

String _$noticesControllerHash() => r'3c3460ef52f728ccdfc95b5b1517d5977aa4a009';

/// The notices screen's state: load, refresh, and optimistic read changes
/// with rollback.
///
/// Saves are optimistic — the list changes at once, then the save runs; if it
/// fails, exactly the notices it changed go back and the [Failure] is
/// returned so the page can offer Retry. A repeated tap while a notice is
/// saving is ignored; an opposite change (e.g. Undo) waits for it first.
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
