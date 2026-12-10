/// Every backend the app can talk to. The ONE place URLs live — never
/// hard-code a host anywhere else, and never switch environment by editing a
/// URL: use `scripts/switch-to-<env>.sh` or a `main_<env>.dart` entry point.
///
/// Native per-environment values (Android label, iOS display name) live in
/// `scripts/envs.conf`, which the same scripts write into the native projects.
///
/// There is no real backend yet (the brief asks for mock data only), so every
/// environment answers from the mock API ([useMockApi]) and the hosts are
/// reserved `.invalid` names that can never resolve. When a real API exists,
/// put its host here and set [useMockApi] to `false` for that environment —
/// nothing else changes (ADR 0006).
enum AppEnvironment {
  dev(
    key: 'dev',
    baseUrl: 'https://api.dev.notice101.invalid',
    enableLogging: true,
    useMockApi: true,
  ),
  stg(
    key: 'stg',
    baseUrl: 'https://api.stg.notice101.invalid',
    enableLogging: true,
    useMockApi: true,
  ),
  prod(
    key: 'prod',
    baseUrl: 'https://api.notice101.invalid',
    enableLogging: false,
    useMockApi: true,
  );

  const AppEnvironment({
    required this.key,
    required this.baseUrl,
    required this.enableLogging,
    required this.useMockApi,
  });

  /// Short id used by the scripts and stored to detect an environment switch.
  final String key;
  final String baseUrl;

  /// Debug logging of requests. Release builds never log, whatever this says.
  final bool enableLogging;

  /// Answer API calls from the bundled mock (`MockNoticesAdapter` on the one
  /// Dio) instead of the network.
  final bool useMockApi;

  bool get isProduction => this == AppEnvironment.prod;
}
