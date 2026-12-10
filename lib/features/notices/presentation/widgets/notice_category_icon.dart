import 'package:flutter/material.dart';

import '../../domain/entities/notice_category.dart';

/// The icon inside a notice's tile.
class NoticeCategoryIcon extends StatelessWidget {
  const NoticeCategoryIcon({required this.category, super.key});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) => Icon(switch (category) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  });
}
