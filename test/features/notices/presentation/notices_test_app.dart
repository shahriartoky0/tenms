import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tenms/core/theme/app_theme.dart';

/// One-time setup for widget tests that use easy_localization.
Future<void> setUpLocalization() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
}

/// [child] inside the app's theme and translations.
Widget noticesTestApp(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => EasyLocalization(
  supportedLocales: const [Locale('en'), Locale('bn')],
  path: 'assets/translations',
  fallbackLocale: const Locale('en'),
  startLocale: locale,
  saveLocale: false,
  useOnlyLangCode: true,
  child: Builder(
    builder: (context) => MaterialApp(
      theme: theme ?? AppTheme.light,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: child,
    ),
  ),
);

/// Pumps until translations have loaded (asset loading is async).
Future<void> pumpLocalized(WidgetTester tester, Widget app) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(app);
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pump();
  await tester.pump();
}
