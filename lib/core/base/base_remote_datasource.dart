import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:logger/logger.dart';

import '../network/api_call_site.dart';
import '../network/exceptions/exceptions.dart';
import '../network/network_error_handler.dart';

/// Base for every remote datasource. Funnels every call through [callApi],
/// the ONE place API traffic is logged (ADR 0008) and where transport errors
/// and non-2xx answers become the app's exception hierarchy.
///
/// Pass the Dio call to [callApi] without awaiting it:
/// `await callApi(dio.get<Object?>(path))`.
abstract class BaseRemoteDataSource {
  BaseRemoteDataSource(this.dio, this.logger);

  final Dio dio;
  final Logger logger;

  Future<Response<T>> callApi<T>(Future<Response<T>> request) async {
    // Captured before the first await, while the caller chain is still on the
    // stack. Debug builds only: no stack capture in release.
    final site = kDebugMode
        ? ApiCallSite.fromStackTrace(StackTrace.current).describe()
        : null;
    final where = site == null ? '' : '$site\n';
    final stopwatch = Stopwatch()..start();

    try {
      final response = await request;

      _debugLog(
        '✅==================== API Response ====================✅\n'
        '$where'
        '${_describeRequest(response.requestOptions)}'
        '➡️ Status: ${response.statusCode}\n'
        '➡️ Duration: ${stopwatch.elapsedMilliseconds} ms\n'
        '➡️ Response: ${_encode(response.data)}',
      );

      final code = response.statusCode ?? -1;
      if (code < 200 || code >= 300) {
        final data = response.data;
        final message = data is Map
            ? (data['message']?.toString() ?? 'Unknown error')
            : 'Unknown error';
        logger.w('${where}API returned non-OK status $code: $message');
        throw ApiException(httpCode: code, message: message);
      }
      return response;
    } on DioException catch (e) {
      _debugLog(
        '❌==================== API Error ====================❌\n'
        '$where'
        '${_describeRequest(e.requestOptions)}'
        '➡️ Status: ${e.response?.statusCode}\n'
        '➡️ Duration: ${stopwatch.elapsedMilliseconds} ms\n'
        '➡️ Response: ${_encode(e.response?.data)}\n'
        '➡️ Message: ${e.message ?? e.type.name}',
      );
      throw handleNetworkError(e);
    } on BaseException {
      rethrow;
    } catch (e) {
      logger.e('${where}Unexpected error: $e');
      throw ApplicationException(message: cleanErrorMessage(e.toString()));
    }
  }

  /// Parses inside a guard so a schema mismatch becomes [JsonFormatException]
  /// (a clean failure) instead of a TypeError crash.
  T parse<T>(Object? data, T Function(Object? data) parser) {
    try {
      return parser(data);
    } catch (e) {
      throw JsonFormatException(message: 'Unexpected response format.');
    }
  }

  /// Dumps carry headers and full bodies, so they are written in debug builds
  /// only (the logger is also off in release).
  void _debugLog(String message) {
    if (kDebugMode) logger.d(message);
  }

  static String _describeRequest(RequestOptions o) =>
      '➡️ URL: ${o.uri}\n'
      '➡️ Method: ${o.method}\n'
      '➡️ Headers: ${_redact(o.headers)}\n'
      '➡️ Request Data: ${_formatRequestData(o.data)}\n';

  static String _formatRequestData(Object? data) {
    if (data is FormData) {
      // Field values and file metadata only, never the bytes.
      return _encode({
        'fields': {for (final f in data.fields) f.key: f.value},
        'files': [
          for (final f in data.files)
            {
              'key': f.key,
              'filename': f.value.filename,
              'contentType': f.value.contentType?.toString(),
              'length': f.value.length,
            },
        ],
      });
    }
    return _encode(data);
  }

  static String _encode(Object? value) {
    final redacted = _redact(value);
    try {
      return jsonEncode(redacted);
    } catch (_) {
      return '$redacted';
    }
  }

  static const String _redacted = '***';

  /// Keys never written to the log, even in debug, matched case-insensitively
  /// at any depth. Add a key here whenever an endpoint sends a new secret.
  static const Set<String> _sensitiveKeys = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'access_token',
    'refresh_token',
    'password',
    'otp',
    'pin',
  };

  static Object? _redact(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString():
              _sensitiveKeys.contains(entry.key.toString().toLowerCase())
              ? _redacted
              : _redact(entry.value),
      };
    }
    if (value is List) return value.map(_redact).toList();
    return value;
  }
}
