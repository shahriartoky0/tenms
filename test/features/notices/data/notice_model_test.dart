import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/features/notices/data/models/notice_model.dart';
import 'package:tenms/features/notices/domain/entities/notice_category.dart';

Map<String, dynamic> _json({String category = 'exams', String? link}) => {
  'id': 'n_1',
  'category': category,
  'title_en': 'Title',
  'title_bn': 'শিরোনাম',
  'body_en': 'Body',
  'body_bn': 'বিবরণ',
  'published_at': '2026-12-10T06:00:00Z',
  'is_read': false,
  'link': ?link,
};

void main() {
  test('maps snake_case JSON to the entity', () {
    final notice = NoticeModel.fromJson(
      _json(link: 'https://example.com/a.pdf'),
    ).toEntity();
    expect(notice.id, 'n_1');
    expect(notice.category, NoticeCategory.exams);
    expect(notice.title('en'), 'Title');
    expect(notice.title('bn'), 'শিরোনাম');
    expect(notice.body('bn'), 'বিবরণ');
    expect(notice.isRead, isFalse);
    expect(notice.link, 'https://example.com/a.pdf');
    expect(notice.publishedAt, DateTime.utc(2026, 12, 10, 6).toLocal());
  });

  test('link is optional', () {
    expect(NoticeModel.fromJson(_json()).toEntity().link, isNull);
  });

  test('an unknown category falls back to general', () {
    expect(
      NoticeModel.fromJson(_json(category: 'sports')).toEntity().category,
      NoticeCategory.general,
    );
  });
}
