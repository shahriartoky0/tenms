import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/features/notices/presentation/models/notice_category.dart';
import 'package:tenms/features/notices/presentation/models/notice_filter.dart';
import 'package:tenms/features/notices/presentation/models/notice_item.dart';

NoticeItem _notice(String id, NoticeCategory category, {bool read = false}) =>
    NoticeItem(
      id: id,
      category: category,
      titleEn: id,
      titleBn: id,
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime(2026),
      isRead: read,
    );

void main() {
  final notices = [
    _notice('a', NoticeCategory.exams),
    _notice('b', NoticeCategory.classes, read: true),
    _notice('c', NoticeCategory.general, read: true),
  ];

  List<String> ids(List<NoticeItem> list) => list.map((n) => n.id).toList();

  test('all keeps everything', () {
    expect(ids(applyFilter(notices, NoticeFilter.all)), ['a', 'b', 'c']);
  });

  test('unread keeps unread only', () {
    expect(ids(applyFilter(notices, NoticeFilter.unread)), ['a']);
  });

  test('unread keeps the open card even though it is now read', () {
    expect(ids(applyFilter(notices, NoticeFilter.unread, openId: 'b')), [
      'a',
      'b',
    ]);
  });

  test('category filters match the category', () {
    expect(ids(applyFilter(notices, NoticeFilter.classes)), ['b']);
    expect(ids(applyFilter(notices, NoticeFilter.general)), ['c']);
  });
}
