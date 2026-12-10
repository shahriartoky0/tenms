import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice.dart';

part 'notice_feed.freezed.dart';

/// What one load returns: the notices plus the server's clock, which relative
/// times ("2 h ago") are measured against.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;
}
