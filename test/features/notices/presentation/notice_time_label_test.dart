import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/features/notices/presentation/formatters/notice_time_label.dart';

void main() {
  final now = DateTime(2026, 12, 10, 12);
  NoticeTimeLabel at(Duration ago) =>
      NoticeTimeLabel.of(now.subtract(ago), now);

  test('under a minute is just now', () {
    expect(at(const Duration(seconds: 30)), isA<JustNow>());
  });

  test('under an hour counts minutes', () {
    final label = at(const Duration(minutes: 42));
    expect(label, isA<MinutesAgo>());
    expect((label as MinutesAgo).minutes, 42);
  });

  test('earlier today counts hours', () {
    final label = at(const Duration(hours: 2, minutes: 10));
    expect((label as HoursAgo).hours, 2);
  });

  test('the previous calendar day is yesterday, even < 24 h ago', () {
    final lateLastNight = NoticeTimeLabel.of(
      DateTime(2026, 12, 9, 23, 30),
      DateTime(2026, 12, 10, 0, 30),
    );
    expect(lateLastNight, isA<Yesterday>());
  });

  test('2–6 days back is a weekday, older is a date', () {
    expect(at(const Duration(days: 3)), isA<Weekday>());
    expect(at(const Duration(days: 9)), isA<CalendarDate>());
  });
}
