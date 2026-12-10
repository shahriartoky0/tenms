import 'package:dio/dio.dart';

import '../../../../core/base/base_remote_datasource.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/exceptions/exceptions.dart';
import '../../../../core/network/interceptors/connectivity_interceptor.dart';
import '../models/notice_feed_model.dart';

/// The notices API (served by `MockNoticesAdapter` while there is no backend).
/// Throws the core exception hierarchy; the repository turns that into a
/// `Failure`.
class NoticesRemoteDataSource extends BaseRemoteDataSource {
  NoticesRemoteDataSource(super.dio, super.logger);

  /// Don't hold the request waiting for the network to return: the screen
  /// shows its error state with Retry instead (brief → Error state), and a
  /// mark-read must fail fast so the rollback is immediate.
  static final _noReplay = Options(
    extra: {ConnectivityInterceptor.retryOnReconnect: false},
  );

  Future<NoticeFeedModel> fetchNotices({bool unreadOnly = false}) async {
    final response = await callApi(
      dio.get<Object?>(
        ApiEndpoints.notices,
        queryParameters: unreadOnly
            ? {ApiEndpoints.filterQuery: ApiEndpoints.filterUnread}
            : null,
        options: _noReplay,
      ),
    );
    return parse(
      response.data,
      (data) => NoticeFeedModel.fromJson(data! as Map<String, dynamic>),
    );
  }

  Future<void> markRead(String id) =>
      _setRead(ApiEndpoints.noticeRead(id), id, read: true);

  Future<void> markUnread(String id) =>
      _setRead(ApiEndpoints.noticeUnread(id), id, read: false);

  /// Returns how many notices the server updated.
  Future<int> markAllRead() async {
    final response = await callApi(
      dio.post<Object?>(ApiEndpoints.noticesReadAll, options: _noReplay),
    );
    return parse(
      response.data,
      (data) => (data! as Map<String, dynamic>)['updated'] as int,
    );
  }

  Future<void> _setRead(String path, String id, {required bool read}) async {
    final response = await callApi(dio.post<Object?>(path, options: _noReplay));
    final confirmed = parse(response.data, (data) {
      final body = data! as Map<String, dynamic>;
      return body['id'] == id && body['is_read'] == read;
    });
    if (!confirmed) {
      throw JsonFormatException(
        message: 'The server did not confirm the save.',
      );
    }
  }
}
