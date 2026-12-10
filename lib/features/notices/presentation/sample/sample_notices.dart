import '../models/notice_category.dart';
import '../models/notice_item.dart';

/// TEMPORARY sample notices so the screen can be built and reviewed before the
/// data layer exists. Replaced by the repository + mock API (12 notices from
/// a bundled JSON) — delete this file then.
///
/// The brief's five notices plus the ones shown in Figma. Times are relative
/// to [now] so the labels always read "2 h ago", "Yesterday", "Mon"….
List<NoticeItem> sampleNotices(DateTime now) {
  DateTime daysAgo(int days, int hour, [int minute = 0]) =>
      DateTime(now.year, now.month, now.day - days, hour, minute);

  return [
    NoticeItem(
      id: 'n_001',
      category: NoticeCategory.exams,
      titleEn: 'Exam routine published',
      titleBn: 'পরীক্ষার রুটিন প্রকাশিত',
      bodyEn:
          'Model Test 2 starts tomorrow at 10:00 AM in Room 304. Please '
          'check your seat plan and arrive 10 minutes early.',
      bodyBn:
          'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় ৩০৪ নম্বর কক্ষে শুরু হবে। আসন '
          'বিন্যাস দেখে নিন এবং ১০ মিনিট আগে উপস্থিত থাকুন।',
      publishedAt: now.subtract(const Duration(hours: 2)),
      isRead: false,
      link: 'https://example.com/notices/model-test-2-routine.pdf',
    ),
    NoticeItem(
      id: 'n_002',
      category: NoticeCategory.classes,
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
      bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      publishedAt: now.subtract(const Duration(hours: 3, minutes: 15)),
      isRead: false,
    ),
    NoticeItem(
      id: 'n_003',
      category: NoticeCategory.classes,
      titleEn: 'New live class added',
      titleBn: 'নতুন লাইভ ক্লাস যোগ হয়েছে',
      bodyEn: 'A live Physics class has been added for Saturday at 7 PM.',
      bodyBn:
          'শনিবার সন্ধ্যা ৭টায় একটি লাইভ পদার্থবিজ্ঞান ক্লাস যোগ করা হয়েছে।',
      publishedAt: daysAgo(1, 18),
      isRead: false,
    ),
    NoticeItem(
      id: 'n_004',
      category: NoticeCategory.exams,
      titleEn: 'Exam reminder',
      titleBn: 'পরীক্ষার অনুস্মারক',
      bodyEn:
          'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.',
      bodyBn:
          'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।',
      publishedAt: daysAgo(1, 16),
      isRead: false,
    ),
    NoticeItem(
      id: 'n_005',
      category: NoticeCategory.classes,
      titleEn: 'Live class recording available',
      titleBn: 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে',
      bodyEn: "Yesterday's English class recording is now available.",
      bodyBn: 'গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।',
      publishedAt: daysAgo(2, 19),
      isRead: true,
    ),
    NoticeItem(
      id: 'n_006',
      category: NoticeCategory.general,
      titleEn: 'Holiday notice',
      titleBn: 'ছুটির বিজ্ঞপ্তি',
      bodyEn: 'Classes will be off on Monday for the national holiday.',
      bodyBn: 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
      publishedAt: daysAgo(3, 11, 59),
      isRead: true,
    ),
    NoticeItem(
      id: 'n_007',
      category: NoticeCategory.general,
      titleEn: 'Fee reminder',
      titleBn: 'ফি পরিশোধের অনুস্মারক',
      bodyEn: "Please pay this month's tuition fee by the 15th.",
      bodyBn: 'অনুগ্রহ করে ১৫ তারিখের মধ্যে এই মাসের টিউশন ফি পরিশোধ করুন।',
      publishedAt: daysAgo(4, 10),
      isRead: true,
    ),
    NoticeItem(
      id: 'n_008',
      category: NoticeCategory.general,
      titleEn: 'App update available',
      titleBn: 'অ্যাপের নতুন সংস্করণ এসেছে',
      bodyEn: 'Update the app to get the latest fixes and features.',
      bodyBn: 'সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।',
      publishedAt: daysAgo(5, 17, 30),
      isRead: true,
    ),
    NoticeItem(
      id: 'n_009',
      category: NoticeCategory.general,
      titleEn: 'Science fair registration open',
      titleBn: 'বিজ্ঞান মেলার নিবন্ধন শুরু',
      bodyEn: 'Register your team for the school science fair by Friday.',
      bodyBn:
          'শুক্রবারের মধ্যে স্কুল বিজ্ঞান মেলার জন্য আপনার দলের নিবন্ধন করুন।',
      publishedAt: daysAgo(6, 9),
      isRead: false,
    ),
    NoticeItem(
      id: 'n_010',
      category: NoticeCategory.exams,
      titleEn: 'Model Test 1 results published',
      titleBn: 'মডেল টেস্ট ১-এর ফলাফল প্রকাশিত',
      bodyEn:
          'Results for Model Test 1 are now available. Open the attachment '
          'to see your marks.',
      bodyBn:
          'মডেল টেস্ট ১-এর ফলাফল এখন পাওয়া যাচ্ছে। নম্বর দেখতে সংযুক্তিটি খুলুন।',
      publishedAt: daysAgo(9, 15),
      isRead: true,
      link: 'https://example.com/notices/model-test-1-results.pdf',
    ),
    NoticeItem(
      id: 'n_011',
      category: NoticeCategory.general,
      titleEn: 'Library hours extended',
      titleBn: 'লাইব্রেরির সময় বাড়ানো হয়েছে',
      bodyEn: 'The library now stays open until 8 PM on weekdays.',
      bodyBn: 'লাইব্রেরি এখন কর্মদিবসে রাত ৮টা পর্যন্ত খোলা থাকবে।',
      publishedAt: daysAgo(12, 12),
      isRead: true,
    ),
    NoticeItem(
      id: 'n_012',
      category: NoticeCategory.classes,
      titleEn: 'Extra Chemistry class',
      titleBn: 'রসায়নের অতিরিক্ত ক্লাস',
      bodyEn: 'An extra Chemistry class will be held on Sunday at 3 PM.',
      bodyBn: 'রবিবার বিকাল ৩টায় রসায়নের একটি অতিরিক্ত ক্লাস হবে।',
      publishedAt: daysAgo(15, 14),
      isRead: true,
    ),
  ];
}
