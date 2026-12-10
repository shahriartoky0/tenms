/// Every API path, relative to `AppEnvironment.baseUrl`. One place, so a
/// renamed endpoint is a one-line change and nothing builds URLs by hand.
abstract final class ApiEndpoints {
  /// `GET` → `{server_time, notices: [...]}`. Add [filterUnread] as the
  /// `filter` query value for unread only.
  static const notices = '/notices';
  static const filterQuery = 'filter';
  static const filterUnread = 'unread';

  /// `POST` → `{id, is_read: true}`.
  static String noticeRead(String id) => '/notices/$id/read';

  /// `POST` → `{id, is_read: false}`. Not in the brief's contract — added for
  /// swipe-to-unread (ADR 0006).
  static String noticeUnread(String id) => '/notices/$id/unread';

  /// `POST` → `{updated: <count>}`.
  static const noticesReadAll = '/notices/read-all';
}
