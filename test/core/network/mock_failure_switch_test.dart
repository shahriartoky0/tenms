import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/network/mock/mock_failure_switch.dart';

import '../../features/notices/notices_fakes.dart';

void main() {
  late InMemoryLocalCache store;

  setUp(() => store = InMemoryLocalCache());

  Map<String, dynamic> saved() =>
      jsonDecode(store.values[MockFailureSwitch.storageKey]!)
          as Map<String, dynamic>;

  test('an armed switch is saved and survives a restart', () async {
    MockFailureSwitch(store: store).failNextLoad = true;
    await pumpEventQueue();

    final restarted = MockFailureSwitch(store: store);
    await restarted.restore();

    expect(restarted.failNextLoad, isTrue);
    expect(restarted.failNextSave, isFalse);
  });

  test('consuming fires once and saves the switch as off', () async {
    final failures = MockFailureSwitch(store: store)..failNextSave = true;

    expect(failures.consumeSave(), isTrue);
    expect(failures.consumeSave(), isFalse);
    await pumpEventQueue();
    expect(saved(), {'load': false, 'save': false});
  });

  test('a corrupt entry restores as both off', () async {
    store.values[MockFailureSwitch.storageKey] = 'not json';
    final failures = MockFailureSwitch(store: store);
    await failures.restore();

    expect(failures.failNextLoad, isFalse);
    expect(failures.failNextSave, isFalse);
  });

  test('without a store it stays in memory only', () {
    final failures = MockFailureSwitch()..failNextLoad = true;
    expect(failures.consumeLoad(), isTrue);
    expect(store.values, isEmpty);
  });
}
