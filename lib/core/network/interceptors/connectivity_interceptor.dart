import 'dart:async';

import 'package:dio/dio.dart';

import '../connectivity_service.dart';

/// When a request fails because the device is offline, waits (up to
/// [waitForReconnect]) for the network to come back and replays it once.
/// The offline banner (core/widgets/offline_banner.dart) tells the user.
///
/// **Non-idempotent requests must opt out** with
/// `Options(extra: {ConnectivityInterceptor.retryOnReconnect: false})`:
/// a lost response does not mean the server never got the request, and
/// replaying a payment/order/transfer could execute it twice.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({
    required ConnectivityService connectivity,
    required Dio retryClient,
    this.waitForReconnect = const Duration(seconds: 30),
  }) : _connectivity = connectivity,
       _retryClient = retryClient;

  static const retryOnReconnect = 'retryOnReconnect';

  final ConnectivityService _connectivity;
  final Dio _retryClient;
  final Duration waitForReconnect;

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_isConnectionError(err) ||
        err.requestOptions.extra[retryOnReconnect] == false) {
      return handler.next(err);
    }
    if (await _connectivity.refresh()) {
      return handler.next(err); // online: a real server problem
    }

    try {
      await _connectivity.onlineChanges
          .firstWhere((online) => online)
          .timeout(waitForReconnect);
    } on TimeoutException {
      return handler.next(err);
    } on StateError {
      return handler.next(err); // stream closed
    }

    try {
      return handler.resolve(
        await _retryClient.fetch<dynamic>(err.requestOptions),
      );
    } on DioException catch (e) {
      return handler.next(e);
    }
  }
}
