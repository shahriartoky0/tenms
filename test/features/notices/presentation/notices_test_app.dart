import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tenms/core/config/app_environment.dart';
import 'package:tenms/core/di/injection.dart';
import 'package:tenms/core/network/mock/mock_failure_switch.dart';
import 'package:tenms/core/theme/app_theme.dart';
import 'package:tenms/features/notices/domain/repositories/notices_repository.dart';
import 'package:tenms/features/notices/domain/usecases/get_notices.dart';
import 'package:tenms/features/notices/domain/usecases/mark_all_notices_read.dart';
import 'package:tenms/features/notices/domain/usecases/mark_notice_read.dart';
import 'package:tenms/features/notices/domain/usecases/mark_notice_unread.dart';

/// One-time setup for widget tests that use easy_localization.
Future<void> setUpLocalization() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
}

/// Registers the notices use cases over [repository] (plus the env and the
/// debug switch the page reads). Call `sl.reset` in tearDown.
MockFailureSwitch registerNoticesFakes(NoticesRepository repository) {
  final failures = MockFailureSwitch();
  sl
    ..registerSingleton<AppEnvironment>(AppEnvironment.dev)
    ..registerSingleton<MockFailureSwitch>(failures)
    ..registerSingleton<NoticesRepository>(repository)
    ..registerSingleton(GetNotices(repository))
    ..registerSingleton(MarkNoticeRead(repository))
    ..registerSingleton(MarkNoticeUnread(repository))
    ..registerSingleton(MarkAllNoticesRead(repository));
  return failures;
}

/// [child] inside a ProviderScope, the app's theme and translations.
Widget noticesTestApp(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => ProviderScope(
  child: EasyLocalization(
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
  ),
);

/// Pumps until translations have loaded (asset loading is async and its
/// time varies). Until then `Localizations` builds nothing under it, so wait
/// for the app's Navigator rather than a fixed delay.
Future<void> pumpLocalized(WidgetTester tester, Widget app) async {
  // rootBundle caches each asset's future. One first loaded inside an earlier
  // test's fake-async zone (e.g. a runtime language switch) never completes
  // here, so start every test with a fresh cache.
  rootBundle.clear();
  await tester.runAsync(() => tester.pumpWidget(app));
  for (var i = 0; i < 40 && find.byType(Navigator).evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
  await tester.pump();
  await tester.pump();
}

/// Loads the app's bundled fonts, so a test measures text as a phone draws
/// it (the default test font draws every glyph as a full square).
Future<void> loadAppFonts() async {
  const families = {
    'Inter': ['Inter-Regular', 'Inter-Medium', 'Inter-SemiBold', 'Inter-Bold'],
    'Lexend': ['Lexend-SemiBold', 'Lexend-Bold'],
    'NotoSansBengali': ['NotoSansBengali-Regular', 'NotoSansBengali-SemiBold'],
  };
  for (final MapEntry(key: family, value: files) in families.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
}
