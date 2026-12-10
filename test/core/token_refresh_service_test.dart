import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/network/token_refresh_service.dart';
import 'package:tenms/core/network/token_store.dart';

class _MemoryStore implements TokenStore {
  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;
  @override
  Future<String?> readRefreshToken() async => refresh;
  @override
  Future<void> save({required String accessToken, String? refreshToken}) async {
    access = accessToken;
    if (refreshToken != null) refresh = refreshToken;
  }

  @override
  Future<void> clear() async => access = refresh = null;
}

String _jwt(DateTime exp) {
  String part(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part({'exp': exp.millisecondsSinceEpoch ~/ 1000})}.sig';
}

void main() {
  late _MemoryStore store;
  setUp(
    () => store = _MemoryStore()
      ..access = _jwt(DateTime.now().add(const Duration(seconds: 5)))
      ..refresh = 'r1',
  );

  test('concurrent refreshes share one call (single-flight)', () async {
    var calls = 0;
    final gate = Completer<void>();
    final svc = TokenRefreshService(
      store: store,
      refreshCall: (rt) async {
        calls++;
        await gate.future;
        return const TokenPair(accessToken: 'new', refreshToken: 'r2');
      },
    );

    final results = Future.wait([
      svc.refresh(),
      svc.refresh(),
      svc.validAccessToken(),
    ]);
    gate.complete();
    expect(await results, ['new', 'new', 'new']);
    expect(calls, 1);
    expect(store.refresh, 'r2');
  });

  test('a fresh token is returned without refreshing', () async {
    store.access = _jwt(DateTime.now().add(const Duration(hours: 1)));
    final svc = TokenRefreshService(
      store: store,
      refreshCall: (_) => throw StateError('must not refresh'),
    );
    expect(await svc.validAccessToken(), store.access);
  });

  test('rejected refresh token → SessionExpiredException', () async {
    final svc = TokenRefreshService(
      store: store,
      refreshCall: (_) => throw const SessionExpiredException(),
    );
    await expectLater(svc.refresh(), throwsA(isA<SessionExpiredException>()));
  });

  test(
    'server errors retry within the window, then surface — never as session expiry',
    () async {
      var calls = 0;
      final svc = TokenRefreshService(
        store: store,
        retryWindow: const Duration(milliseconds: 50),
        refreshCall: (_) async {
          calls++;
          throw const RefreshUnavailableException(
            503,
            retryAfter: Duration(milliseconds: 10),
          );
        },
      );
      await expectLater(
        svc.refresh(),
        throwsA(isA<RefreshUnavailableException>()),
      );
      expect(calls, greaterThan(1));
    },
  );

  test('a late result for a replaced session does not overwrite it', () async {
    final svc = TokenRefreshService(
      store: store,
      refreshCall: (_) async {
        // A new login happens while the old refresh is in flight.
        await store.save(
          accessToken: 'login-token',
          refreshToken: 'login-refresh',
        );
        return const TokenPair(accessToken: 'stale', refreshToken: 'stale-r');
      },
    );
    expect(await svc.refresh(), 'login-token');
    expect(store.refresh, 'login-refresh');
  });
}
