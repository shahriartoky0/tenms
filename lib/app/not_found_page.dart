import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../core/widgets/app_button.dart';
import '../core/widgets/app_logo.dart';
import '../core/widgets/app_state_view.dart';
import 'router.dart';

/// Shown for an unknown route.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppStateView(
      illustration: const AppLogo(size: 64),
      title: 'app.notFound.title'.tr(),
      message: 'app.notFound.message'.tr(),
      action: AppButton(
        label: 'app.notFound.goHome'.tr(),
        onPressed: AppNavigation.toRoot,
      ),
    ),
  );
}
