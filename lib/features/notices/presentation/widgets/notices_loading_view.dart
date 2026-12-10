import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_skeleton.dart';

/// Five skeleton rows while notices load (Figma "Notices — Loading").
class NoticesLoadingView extends StatelessWidget {
  const NoticesLoadingView({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    child: AppSkeletonList(semanticLabel: 'notices.loading'.tr()),
  );
}
