/// Every API path, relative to `AppEnvironment.baseUrl`. One place, so a
/// renamed endpoint is a one-line change and nothing builds URLs by hand.
abstract final class ApiEndpoints {
  // Auth — used by the token refresh flow (core/network/token_refresh_service.dart).
  static const refreshToken = '/auth/refresh';

  // Example feature (jsonplaceholder). Delete with the example feature.
  static const posts = '/posts';
  static String post(int id) => '/posts/$id';
}
