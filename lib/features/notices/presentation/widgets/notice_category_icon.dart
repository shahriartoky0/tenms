import 'package:flutter/material.dart';

import '../models/notice_category.dart';

/// The icon inside a notice's tile. Material icons stand in for Figma's raster
/// images (two don't export, and none adapt to dark mode).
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
