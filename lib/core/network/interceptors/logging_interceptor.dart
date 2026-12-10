import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Debug-only request/response log. Redacts credentials; truncates bodies.
/// Never added in release builds (see DioClient).
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger, {this.maxBody = 2000});

  final Logger _logger;
  final int maxBody;
  static const _startKey = 'logStart';
  static const _redacted = {'authorization', 'cookie', 'x-api-key'};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    _logger.d(
      '→ ${options.method} ${options.uri}\n'
      'headers: ${_redact(options.headers)}\n'
      'body: ${_trim(options.data is FormData ? '<form-data>' : options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.d(
      '← ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri} '
      '(${_elapsed(response.requestOptions)})\n${_trim(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.w(
      '✗ ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.method} '
      '${err.requestOptions.uri} (${_elapsed(err.requestOptions)})\n${_trim(err.response?.data ?? err.message)}',
    );
    handler.next(err);
  }

  Map<String, dynamic> _redact(Map<String, dynamic> headers) => {
    for (final e in headers.entries)
      e.key: _redacted.contains(e.key.toLowerCase()) ? '***' : e.value,
  };

  String _trim(Object? data) {
    final s = '$data';
    return s.length <= maxBody
        ? s
        : '${s.substring(0, maxBody)}… (${s.length} chars)';
  }

  String _elapsed(RequestOptions o) {
    final start = o.extra[_startKey];
    return start is DateTime
        ? '${DateTime.now().difference(start).inMilliseconds}ms'
        : '?';
  }
}
