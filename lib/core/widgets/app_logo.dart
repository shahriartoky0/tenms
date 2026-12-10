import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../constants/app_assets.dart';

/// The app's brand logo — the same image as the launcher icon and splash.
/// Square, with rounded corners scaled to [size].
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'app.title'.tr(),
      child: ClipRRect(
        // Corner scales with size so it reads like an app icon at any size.
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.asset(
          AppAssets.appLogo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          // Decode at display size, not the 1024 px source.
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        ),
      ),
    );
  }
}
