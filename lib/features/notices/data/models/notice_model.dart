import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';

part 'notice_model.freezed.dart';
part 'notice_model.g.dart';

/// One notice as the API sends it (snake_case JSON).
@freezed
abstract class NoticeModel with _$NoticeModel {
  const factory NoticeModel({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
    String? link,
  }) = _NoticeModel;

  const NoticeModel._();

  factory NoticeModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeModelFromJson(json);

  /// An unknown category from a newer server shows as `general` instead of
  /// failing the whole list. Times are shown in the device's zone.
  Notice toEntity() => Notice(
    id: id,
    category:
        NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt.toLocal(),
    isRead: isRead,
    link: link,
  );
}
