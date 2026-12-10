/// Every backend the app can talk to. The ONE place URLs live — never
/// hard-code a host anywhere else, and never switch environment by editing a
/// URL: use `scripts/switch-to-<env>.sh` or a `main_<env>.dart` entry point.
///
/// Native per-environment values (Android label, iOS display name) live in
/// `scripts/envs.conf`, which the same scripts write into the native projects.
enum AppEnvironment {
  dev(
    key: 'dev',
    // Example backend so the template's example feature works out of the box.
    // Replace with your dev API.
    baseUrl: 'https://jsonplaceholder.typicode.com',
    enableLogging: true,
  ),
  stg(key: 'stg', baseUrl: 'https://api.stg.example.com', enableLogging: true),
  prod(key: 'prod', baseUrl: 'https://api.example.com', enableLogging: false);

  const AppEnvironment({
    required this.key,
    required this.baseUrl,
    required this.enableLogging,
  });

  /// Short id used by the scripts and stored to detect an environment switch.
  final String key;
  final String baseUrl;

  /// Debug logging of requests. Release builds never log, whatever this says.
  final bool enableLogging;

  bool get isProduction => this == AppEnvironment.prod;
}
