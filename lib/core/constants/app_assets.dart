/// Bundled asset paths — the one place a path string lives.
abstract final class AppAssets {
  /// Brand logo. Also the source for the launcher icons and native splash
  /// (`flutter_launcher_icons` / `flutter_native_splash` in pubspec.yaml).
  static const appLogo = 'assets/images/app_logo.jpeg';

  /// Seed data the mock API serves (12 notices, en + bn).
  static const mockNotices = 'assets/mock/notices.json';
}
