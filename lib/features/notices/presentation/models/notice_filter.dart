import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice.dart';

/// The filter chips above the list.
enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  NoticeCategory? get category => switch (this) {
    exams => NoticeCategory.exams,
    classes => NoticeCategory.classes,
    general => NoticeCategory.general,
    all || unread => null,
  };
}

/// The notices to show for [filter].
///
/// Under [NoticeFilter.unread] the open card ([openId]) stays, so it doesn't
/// vanish as opening marks it read.
List<Notice> applyFilter(
  List<Notice> notices,
  NoticeFilter filter, {
  String? openId,
}) => switch (filter) {
  NoticeFilter.all => notices,
  NoticeFilter.unread =>
    notices.where((n) => !n.isRead || n.id == openId).toList(),
  _ => notices.where((n) => n.category == filter.category).toList(),
};
