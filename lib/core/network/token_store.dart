import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the session tokens live. The network layer depends on this
/// interface only — never on a feature's user cache — so the auth feature can
/// change without touching `core/`.
abstract class TokenStore {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> save({required String accessToken, String? refreshToken});
  Future<void> clear();
}

/// [TokenStore] backed by the platform keystore/keychain, with an in-memory
/// copy so the per-request read is free.
class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _accessKey = 'auth.access_token';
  static const _refreshKey = 'auth.refresh_token';

  String? _access;
  String? _refresh;
  bool _loaded = false;

  Future<void> _load() async {
    if (_loaded) return;
    _access = await _storage.read(key: _accessKey);
    _refresh = await _storage.read(key: _refreshKey);
    _loaded = true;
  }

  @override
  Future<String?> readAccessToken() async {
    await _load();
    return _access;
  }

  @override
  Future<String?> readRefreshToken() async {
    await _load();
    return _refresh;
  }

  @override
  Future<void> save({required String accessToken, String? refreshToken}) async {
    _access = accessToken;
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      _refresh = refreshToken;
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
    _loaded = true;
  }

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
    _loaded = true;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
