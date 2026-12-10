import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../storage/local_cache.dart';

/// The debug switch the brief asks for: makes the **next** load or the
/// **next** save of the mock API fail exactly once, so the error state and
/// the rollback can be shown on demand. No random errors anywhere else.
///
/// Lives in core (not in a feature's `data/`) so the screen's debug footer can
/// arm it without importing the data layer; the mock adapter consumes it.
///
/// With a [store], the switches survive an app restart: an armed "fail next
/// load" then hits the first load after relaunch (the full error screen).
/// Call [restore] once at startup.
class MockFailureSwitch extends ChangeNotifier {
  MockFailureSwitch({LocalCache? store}) : _store = store;

  final LocalCache? _store;

  static const storageKey = 'debug.mock_failures';

  bool _failNextLoad = false;
  bool _failNextSave = false;

  bool get failNextLoad => _failNextLoad;
  bool get failNextSave => _failNextSave;

  set failNextLoad(bool value) {
    if (value == _failNextLoad) return;
    _failNextLoad = value;
    _changed();
  }

  set failNextSave(bool value) {
    if (value == _failNextSave) return;
    _failNextSave = value;
    _changed();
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

  /// Loads the saved switches. A missing or corrupt entry means both off.
  Future<void> restore() async {
    final raw = await _store?.read(storageKey);
    if (raw == null) return;
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      _failNextLoad = saved['load'] == true;
      _failNextSave = saved['save'] == true;
    } on Object {
      _failNextLoad = false;
      _failNextSave = false;
    }
    notifyListeners();
  }

  void _changed() {
    notifyListeners();
    final store = _store;
    if (store == null) return;
    // Taps never wait on disk.
    unawaited(
      store.write(
        storageKey,
        jsonEncode({'load': _failNextLoad, 'save': _failNextSave}),
      ),
    );
  }
}
