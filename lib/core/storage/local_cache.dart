/// Small key/value cache for offline-first reads (last good response, user
/// preferences that aren't secrets). One interface, one implementation chosen
/// at generation time (hive) in `app_local_cache.dart`.
///
/// NOT for secrets — the app has none (mock data only, no auth).
abstract class LocalCache {
  Future<void> init();
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> clear();
}
