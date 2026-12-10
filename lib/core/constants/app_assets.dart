/// Bundled asset paths — the one place a path string lives.
abstract final class AppAssets {
  /// Brand logo. Also the source for the launcher icons and native splash
  /// (`flutter_launcher_icons` / `flutter_native_splash` in pubspec.yaml).
  static const appLogo = 'assets/images/app_logo.jpeg';

  /// 3-D illustrations (1024 px, each on its own soft background).
  /// Exams notices and the "No notices yet" state.
  static const illustrationMegaphone = 'assets/images/mic_icon.jpeg';

  /// Classes notices.
  static const illustrationCamera = 'assets/images/camera_icon.jpeg';

  /// General notices.
  static const illustrationDocument = 'assets/images/file_icon.jpeg';

  /// The "Couldn't load notices" error state.
  static const illustrationWarning = 'assets/images/warning_icon.jpeg';

  /// Seed data the mock API serves (12 notices, en + bn).
  static const mockNotices = 'assets/mock/notices.json';
}
