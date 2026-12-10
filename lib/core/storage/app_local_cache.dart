import 'package:hive_ce_flutter/hive_flutter.dart';

import 'local_cache.dart';

/// [LocalCache] on a Hive CE box of strings. Hive CE is the maintained,
/// API-compatible fork of the original `hive` package. Values are JSON
/// strings, so no TypeAdapters/codegen are needed; add typed boxes with
/// adapters only where measured performance calls for it.
class AppLocalCache implements LocalCache {
  static const _boxName = 'app_cache';
  late Box<String> _box;

  @override
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  @override
  Future<String?> read(String key) async => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<void> clear() async => _box.clear();
}
