import 'dart:async' as async;
import 'dart:io';

import 'package:equatable/equatable.dart';

import '../network/exceptions/exceptions.dart';

/// What a repository returns on the left of `Either<Failure, T>`. The UI shows
/// [message]; logic branches on the type / [ServerFailure.isRetryable].
abstract class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  /// Unclassified — treated as NOT retryable, so an unknown error can never
  /// become a retry loop.
  ServerFailure(String raw)
    : statusCode = null,
      isConnectivity = false,
      _retryable = false,
      super(_clean(raw));

  ServerFailure._classified(
    String raw, {
    this.statusCode,
    this.isConnectivity = false,
    bool retryable = false,
  }) : _retryable = retryable,
       super(_clean(raw));

  /// Classifies whatever a datasource threw.
  ///
  /// Retryable: no response at all, `408`, `425`, `429` and every `5xx`.
  /// Permanent: any other `4xx`, `401` (refresh already failed by the time it
  /// surfaces here), a cancelled request, and anything unrecognised.
  factory ServerFailure.from(Object error) {
    final raw = error.toString();
    if (error is NetworkException ||
        error is TimeoutException ||
        error is SocketException ||
        error is async.TimeoutException) {
      return ServerFailure._classified(
        raw,
        isConnectivity: true,
        retryable: true,
      );
    }
    if (error is ApiException) {
      final code = error.httpCode;
      return ServerFailure._classified(
        raw,
        statusCode: code > 0 ? code : null,
        retryable: _isRetryableStatus(code),
      );
    }
    return ServerFailure(raw);
  }

  /// HTTP status, or null when no response arrived / unclassified.
  final int? statusCode;

  /// The request never got an answer (offline, DNS, timeout). The only case
  /// where "you're offline" is a true thing to tell the user.
  final bool isConnectivity;

  final bool _retryable;

  /// Whether sending the same request again could succeed.
  bool get isRetryable => _retryable;

  static bool _isRetryableStatus(int code) =>
      code == HttpStatus.requestTimeout ||
      code == 425 ||
      code == HttpStatus.tooManyRequests ||
      code >= 500;

  static String _clean(String raw) {
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length);
    }
    if (raw.startsWith('DioException') || raw.startsWith('DioError')) {
      return 'Connection error. Please try again.';
    }
    return raw;
  }

  @override
  List<Object?> get props => [message, statusCode, isConnectivity];
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
