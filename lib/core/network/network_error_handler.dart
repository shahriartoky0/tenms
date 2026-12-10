import 'dart:io';

import 'package:dio/dio.dart';

import 'exceptions/exceptions.dart';

const _genericServerMessage = 'Something went wrong on the server.';

/// Strips Dart/Dio boilerplate from a raw exception message so the user sees
/// a clean sentence.
String cleanErrorMessage(String raw) {
  if (raw.startsWith('Exception: ')) return raw.substring('Exception: '.length);
  if (raw.startsWith('DioException') || raw.startsWith('DioError')) {
    return 'Connection error. Please try again.';
  }
  return raw;
}

/// Maps a [DioException] to the app's exception hierarchy.
BaseException handleNetworkError(DioException e) {
  switch (e.type) {
    case DioExceptionType.cancel:
      return ApplicationException(message: 'The request was cancelled.');
    case DioExceptionType.connectionTimeout:
      return ConnectTimeoutException(
        message: 'Could not reach the server. Please try again.',
      );
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.transformTimeout:
      return TimeoutException(message: 'The connection timed out.');
    case DioExceptionType.connectionError:
      return NetworkException(message: 'No internet connection.');
    case DioExceptionType.unknown:
      return e.error is SocketException
          ? NetworkException(message: 'No internet connection.')
          : ApplicationException(
              message: cleanErrorMessage(e.message ?? e.toString()),
            );
    case DioExceptionType.badCertificate:
      return ApplicationException(message: 'Invalid SSL certificate.');
    case DioExceptionType.badResponse:
      return _fromResponse(e.response);
  }
}

/// Reads a message out of the common error body shapes:
/// `{message}`, `{error: "..."}`, `{error: {message}}`, `{errors: {field: [msg]}}`.
BaseException _fromResponse(Response<dynamic>? response) {
  final code = response?.statusCode ?? -1;
  var message = _genericServerMessage;
  var status = '';

  final data = response?.data;
  if (data is Map) {
    status = data['status']?.toString() ?? '';
    final errors = data['errors'];
    final error = data['error'];
    if (errors is Map &&
        errors.isNotEmpty &&
        errors.values.first is List &&
        (errors.values.first as List).isNotEmpty) {
      message = (errors.values.first as List).first.toString();
    } else if (data['message'] != null) {
      message = data['message'].toString();
    } else if (error is Map && error['message'] != null) {
      message = error['message'].toString();
    } else if (error != null) {
      message = error.toString();
    }
  }

  return switch (code) {
    HttpStatus.unauthorized => UnauthorizedException(
      message: message,
      status: status,
    ),
    HttpStatus.notFound => NotFoundException(message: message, status: status),
    HttpStatus.serviceUnavailable => ServiceUnavailableException(
      message: 'Service is temporarily unavailable.',
      status: status,
    ),
    _ => ApiException(httpCode: code, message: message, status: status),
  };
}
