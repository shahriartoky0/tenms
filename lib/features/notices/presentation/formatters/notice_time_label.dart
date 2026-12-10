import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// How long ago a notice was published, as a category the UI can word in
/// any language. Kept free of strings so it is easy to test.
sealed class NoticeTimeLabel {
  const NoticeTimeLabel();

  /// Classifies [publishedAt] against [now] (the server's clock once the data
  /// layer exists).
  factory NoticeTimeLabel.of(DateTime publishedAt, DateTime now) {
    final age = now.difference(publishedAt);
    if (age.inMinutes < 1) return const JustNow();
    if (age.inHours < 1) return MinutesAgo(age.inMinutes);
    final today = _dateOnly(now);
    final day = _dateOnly(publishedAt);
    final days = today.difference(day).inDays;
    if (days == 0) return HoursAgo(age.inHours);
    if (days == 1) return const Yesterday();
    if (days < 7) return Weekday(publishedAt);
    return CalendarDate(publishedAt);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The label in the current locale, with locale digits (Bangla in `bn`).
  String format(BuildContext context) {
    final locale = context.locale.toLanguageTag();
    String number(int n) => NumberFormat.decimalPattern(locale).format(n);
    return switch (this) {
      JustNow() => 'notices.time.justNow'.tr(),
      MinutesAgo(:final minutes) => 'notices.time.minutesAgo'.tr(
        args: [number(minutes)],
      ),
      HoursAgo(:final hours) => 'notices.time.hoursAgo'.tr(
        args: [number(hours)],
      ),
      Yesterday() => 'notices.time.yesterday'.tr(),
      Weekday(:final date) => DateFormat.E(locale).format(date),
      CalendarDate(:final date) => DateFormat.MMMd(locale).format(date),
    };
  }
}

class JustNow extends NoticeTimeLabel {
  const JustNow();
}

class MinutesAgo extends NoticeTimeLabel {
  const MinutesAgo(this.minutes);
  final int minutes;
}

class HoursAgo extends NoticeTimeLabel {
  const HoursAgo(this.hours);
  final int hours;
}

class Yesterday extends NoticeTimeLabel {
  const Yesterday();
}

class Weekday extends NoticeTimeLabel {
  const Weekday(this.date);
  final DateTime date;
}

class CalendarDate extends NoticeTimeLabel {
  const CalendarDate(this.date);
  final DateTime date;
}
