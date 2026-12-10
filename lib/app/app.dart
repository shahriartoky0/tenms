import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_snackbar.dart';
import '../core/widgets/offline_banner.dart';
import 'app_providers.dart';
import 'router.dart';

/// The root widget: app-wide providers (riverpod), theme, localization
/// (easy_localization), router (go_router), and the global offline banner.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: ThemeModeBuilder(
        builder: (context, themeMode) => MaterialApp.router(
          routerConfig: appRouterConfig,
          onGenerateTitle: (context) => 'app.title'.tr(),
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          builder: (context, child) => OfflineBanner(
            connectivity: sl(),
            message: 'app.offline'.tr(),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
