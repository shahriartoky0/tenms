// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_failure_switch_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The debug "fail next load / save" switch, or `null` when the app talks to
/// a real API (then the debug footer is hidden).

@ProviderFor(mockFailureSwitch)
final mockFailureSwitchProvider = MockFailureSwitchProvider._();

/// The debug "fail next load / save" switch, or `null` when the app talks to
/// a real API (then the debug footer is hidden).

final class MockFailureSwitchProvider
    extends
        $FunctionalProvider<
          MockFailureSwitch?,
          MockFailureSwitch?,
          MockFailureSwitch?
        >
    with $Provider<MockFailureSwitch?> {
  /// The debug "fail next load / save" switch, or `null` when the app talks to
  /// a real API (then the debug footer is hidden).
  MockFailureSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockFailureSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockFailureSwitchHash();

  @$internal
  @override
  $ProviderElement<MockFailureSwitch?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MockFailureSwitch? create(Ref ref) {
    return mockFailureSwitch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockFailureSwitch? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockFailureSwitch?>(value),
    );
  }
}

String _$mockFailureSwitchHash() => r'c1e05591389d6650809b0a1cc5b2afb9297d7c53';
