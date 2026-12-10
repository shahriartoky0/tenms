/// Every API path, relative to `AppEnvironment.baseUrl`. One place, so a
/// renamed endpoint is a one-line change and nothing builds URLs by hand.
///
/// Empty for now: the notices paths (`/notices`, `/notices/{id}/read`,
/// `/notices/read-all`) arrive with the data layer.
abstract final class ApiEndpoints {}
