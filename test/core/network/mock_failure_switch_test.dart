import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/network/mock/mock_failure_switch.dart';

void main() {
  test('an armed switch fires once, then disarms itself', () {
    final failures = MockFailureSwitch()..failNextLoad = true;

    expect(failures.consumeLoad(), isTrue);
    expect(failures.failNextLoad, isFalse);
    expect(failures.consumeLoad(), isFalse);
  });

  test('disarming before it fires means nothing fails', () {
    final failures = MockFailureSwitch()
      ..failNextSave = true
      ..failNextSave = false;

    expect(failures.consumeSave(), isFalse);
  });

  test('load and save are independent', () {
    final failures = MockFailureSwitch()..failNextSave = true;

    expect(failures.consumeLoad(), isFalse);
    expect(failures.consumeSave(), isTrue);
  });
}
