import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/widgets/app_asset_image.dart';
import '../../domain/entities/notice_category.dart';

/// The picture inside a notice's tile; fills the tile, which clips it.
class NoticeCategoryIcon extends StatelessWidget {
  const NoticeCategoryIcon({required this.category, super.key});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) => AppAssetImage(
    switch (category) {
      NoticeCategory.exams => AppAssets.illustrationMegaphone,
      NoticeCategory.classes => AppAssets.illustrationCamera,
      NoticeCategory.general => AppAssets.illustrationDocument,
    },
    width: AppSizes.iconTile,
    height: AppSizes.iconTile,
    dimInDark: true,
  );
}
