import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_category.dart';

part 'notice.freezed.dart';

/// One school notice. Content arrives in both languages; [title] / [body]
/// pick one for a language code.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,

    /// Optional attachment link, shown as a chip when the notice is open.
    String? link,
  }) = _Notice;

  const Notice._();

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;
  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}
