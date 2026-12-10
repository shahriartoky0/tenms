import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/error/failures.dart';
import 'package:tenms/core/error/guard.dart';
import 'package:tenms/core/network/exceptions/exceptions.dart';

void main() {
  group('ServerFailure.from', () {
    test('connectivity errors are retryable and flagged', () {
      for (final e in [
        NetworkException(message: 'offline'),
        TimeoutException(message: 'slow'),
        const SocketException('dns'),
      ]) {
        final f = ServerFailure.from(e);
        expect(f.isConnectivity, isTrue, reason: '$e');
        expect(f.isRetryable, isTrue, reason: '$e');
      }
    });

    test('5xx, 408, 429 are retryable; other 4xx are not', () {
      expect(
        ServerFailure.from(
          ApiException(httpCode: 503, message: 'x'),
        ).isRetryable,
        isTrue,
      );
      expect(
        ServerFailure.from(
          ApiException(httpCode: 429, message: 'x'),
        ).isRetryable,
        isTrue,
      );
      expect(
        ServerFailure.from(
          ApiException(httpCode: 408, message: 'x'),
        ).isRetryable,
        isTrue,
      );
      expect(
        ServerFailure.from(
          ApiException(httpCode: 400, message: 'x'),
        ).isRetryable,
        isFalse,
      );
      expect(
        ServerFailure.from(UnauthorizedException(message: 'x')).isRetryable,
        isFalse,
      );
    });

    test('unknown errors are never retryable and keep a clean message', () {
      final f = ServerFailure.from(Exception('boom'));
      expect(f.isRetryable, isFalse);
      expect(f.message, 'boom');
    });
  });

  test('guard wraps values and errors', () async {
    expect((await guard(() async => 42)).getOrElse(() => 0), 42);
    final left = await guard<int>(
      () async => throw ApiException(httpCode: 500, message: 'down'),
    );
    expect(left.isLeft(), isTrue);
    left.fold((f) => expect(f.message, 'down'), (_) => fail('expected Left'));
  });
}
