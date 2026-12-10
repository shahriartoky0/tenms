import 'notice_category.dart';
import 'notice_item.dart';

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
/// Under [NoticeFilter.unread], the card the user just opened ([openId])
/// stays visible even though opening marked it read — otherwise it would
/// vanish from under their finger.
List<NoticeItem> applyFilter(
  List<NoticeItem> notices,
  NoticeFilter filter, {
  String? openId,
}) => switch (filter) {
  NoticeFilter.all => notices,
  NoticeFilter.unread =>
    notices.where((n) => !n.isRead || n.id == openId).toList(),
  _ => notices.where((n) => n.category == filter.category).toList(),
};
