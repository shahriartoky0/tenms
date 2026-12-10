import 'package:flutter/material.dart';

import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_snackbar.dart';
import '../core/widgets/offline_banner.dart';
import '../l10n/app_localizations.dart';
import 'app_providers.dart';
import 'router.dart';
import 'session_expiry_listener.dart';

/// The root widget: app-wide providers (riverpod), theme, router
/// (go_router), and the global overlays (offline banner, session expiry).
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: ThemeModeBuilder(
        builder: (context, themeMode) => MaterialApp.router(
          routerConfig: appRouterConfig,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => SessionExpiryListener(
            child: OfflineBanner(
              connectivity: sl(),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
