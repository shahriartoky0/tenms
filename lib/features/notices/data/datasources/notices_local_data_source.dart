import 'dart:convert';

import '../../../../core/storage/local_cache.dart';

/// The read state the user last saved successfully, by notice id. Kept on the
/// device so it survives an app restart (the mock API's memory does not).
class NoticesLocalDataSource {
  NoticesLocalDataSource(this._cache);

  final LocalCache _cache;

  static const key = 'notices.read_state';

  Future<Map<String, bool>> readStates() async {
    final raw = await _cache.read(key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (id, read) => MapEntry(id, read as bool),
      );
    } on Object {
      return {}; // corrupt entry: start fresh rather than crash the list
    }
  }

  /// Merges [updates] over what is stored.
  Future<void> saveStates(Map<String, bool> updates) async {
    if (updates.isEmpty) return;
    final merged = {...await readStates(), ...updates};
    await _cache.write(key, jsonEncode(merged));
  }
}
