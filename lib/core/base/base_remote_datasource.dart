import 'package:dio/dio.dart';

import '../network/exceptions/exceptions.dart';
import '../network/network_error_handler.dart';

/// Base for every remote datasource. Gets the app's configured [Dio] injected
/// and funnels every call through [callApi], which turns transport errors and
/// non-2xx answers into the app's exception hierarchy. Logging is done by the
/// LoggingInterceptor, not here.
abstract class BaseRemoteDataSource {
  BaseRemoteDataSource(this.dio);

  final Dio dio;

  Future<Response<T>> callApi<T>(Future<Response<T>> request) async {
    try {
      final response = await request;
      final code = response.statusCode ?? -1;
      if (code < 200 || code >= 300) {
        final data = response.data;
        final message = data is Map
            ? (data['message']?.toString() ?? 'Unknown error')
            : 'Unknown error';
        throw ApiException(httpCode: code, message: message);
      }
      return response;
    } on DioException catch (e) {
      throw handleNetworkError(e);
    } on BaseException {
      rethrow;
    } catch (e) {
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
}
