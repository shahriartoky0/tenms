import 'package:flutter/foundation.dart';

/// The debug switch the brief asks for: makes the **next** load or the
/// **next** save of the mock API fail exactly once, so the error state and
/// the rollback can be shown on demand. No random errors anywhere else.
///
/// Lives in core (not in a feature's `data/`) so the screen's debug footer can
/// arm it without importing the data layer; the mock adapter consumes it.
/// In memory only: an app restart starts with both switches off.
class MockFailureSwitch extends ChangeNotifier {
  bool _failNextLoad = false;
  bool _failNextSave = false;

  bool get failNextLoad => _failNextLoad;
  bool get failNextSave => _failNextSave;

  set failNextLoad(bool value) {
    if (value == _failNextLoad) return;
    _failNextLoad = value;
    notifyListeners();
  }

  set failNextSave(bool value) {
    if (value == _failNextSave) return;
    _failNextSave = value;
    notifyListeners();
  }

  /// True once if a load failure is armed, and disarms it.
  bool consumeLoad() {
    if (!_failNextLoad) return false;
    failNextLoad = false;
    return true;
  }

  /// True once if a save failure is armed, and disarms it.
  bool consumeSave() {
    if (!_failNextSave) return false;
    failNextSave = false;
    return true;
  }
}
