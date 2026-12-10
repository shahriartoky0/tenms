import 'package:flutter/foundation.dart';

import 'notice_category.dart';

/// One notice as the screen shows it. Content comes in both languages; the
/// widgets pick one with [title] / [body] for the current locale.
///
/// A presentation view model: when the domain layer lands, providers map the
/// domain `Notice` entity to this.
@immutable
class NoticeItem {
  const NoticeItem({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.link,
  });

  final String id;
  final NoticeCategory category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final DateTime publishedAt;
  final bool isRead;

  /// Optional attachment link, shown as a chip when the notice is open.
  final String? link;

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;
  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;

  NoticeItem copyWith({bool? isRead}) => NoticeItem(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead ?? this.isRead,
    link: link,
  );

  @override
  bool operator ==(Object other) =>
      other is NoticeItem &&
      other.id == id &&
      other.category == category &&
      other.titleEn == titleEn &&
      other.titleBn == titleBn &&
      other.bodyEn == bodyEn &&
      other.bodyBn == bodyBn &&
      other.publishedAt == publishedAt &&
      other.isRead == isRead &&
      other.link == link;

  @override
  int get hashCode => Object.hash(
    id,
    category,
    titleEn,
    titleBn,
    bodyEn,
    bodyBn,
    publishedAt,
    isRead,
    link,
  );
}
