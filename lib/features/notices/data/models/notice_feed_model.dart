import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice_feed.dart';
import 'notice_model.dart';

part 'notice_feed_model.freezed.dart';
part 'notice_feed_model.g.dart';

/// `GET /notices` body: `{server_time, notices: [...]}`.
@freezed
abstract class NoticeFeedModel with _$NoticeFeedModel {
  const factory NoticeFeedModel({
    @JsonKey(name: 'server_time') required DateTime serverTime,
    required List<NoticeModel> notices,
  }) = _NoticeFeedModel;

  const NoticeFeedModel._();

  factory NoticeFeedModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeFeedModelFromJson(json);

  NoticeFeed toEntity() => NoticeFeed(
    serverTime: serverTime.toLocal(),
    notices: [for (final n in notices) n.toEntity()],
  );
}
