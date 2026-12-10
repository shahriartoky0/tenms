import 'dart:io';

import 'package:dio/dio.dart';

/// Adds `x-platform: ios|android` so the backend can tell clients apart.
class PlatformHeaderInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['x-platform'] = Platform.isIOS ? 'ios' : 'android';
    handler.next(options);
  }
}
