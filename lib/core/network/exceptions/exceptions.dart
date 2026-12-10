import 'dart:io';

/// What the data layer throws. Repositories turn these into a [Failure] with
/// `guard()` (core/error/guard.dart) — they never reach the UI as exceptions.
abstract class BaseException implements Exception {
  BaseException({required this.message});
  final String message;

  @override
  String toString() => message;
}

/// The server answered with a non-2xx status.
class ApiException extends BaseException {
  ApiException({
    required this.httpCode,
    required super.message,
    this.status = '',
  });
  final int httpCode;

  /// Optional app-level status/code from the response body.
  final String status;
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({required super.message, super.status})
    : super(httpCode: HttpStatus.unauthorized);
}

class NotFoundException extends ApiException {
  NotFoundException({required super.message, super.status})
    : super(httpCode: HttpStatus.notFound);
}

class ServiceUnavailableException extends ApiException {
  ServiceUnavailableException({required super.message, super.status})
    : super(httpCode: HttpStatus.serviceUnavailable);
}

/// No usable network at all (offline, DNS failure).
class NetworkException extends BaseException {
  NetworkException({required super.message});
}

/// The request was sent (or attempted) but no answer arrived in time.
class TimeoutException extends BaseException {
  TimeoutException({required super.message});
}

/// No connection could be opened in time. Its own type so a failure can be
/// classified as connectivity (and so retryable).
class ConnectTimeoutException extends TimeoutException {
  ConnectTimeoutException({required super.message});
}

/// The response body was not what the parser expected.
class JsonFormatException extends BaseException {
  JsonFormatException({required super.message});
}

/// Anything else that went wrong inside the app (cancelled request, bad
/// certificate, an unexpected error in parsing).
class ApplicationException extends BaseException {
  ApplicationException({required super.message});
}
