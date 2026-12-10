/// Where an API call came from, read from the stack trace at `callApi`:
/// the first controller, use case, repository and datasource frame of a
/// feature.
///
/// Debug aid only (see `BaseRemoteDataSource.callApi`). Each value is
/// `Class.method (package:…/file.dart:line)`, or null when that layer is not
/// in the trace.
class ApiCallSite {
  const ApiCallSite({
    this.controller,
    this.useCase,
    this.repository,
    this.datasource,
  });

  final String? controller;
  final String? useCase;
  final String? repository;
  final String? datasource;

  /// Matches `#3      GetNotices.call (package:tenms/features/…/x.dart:105:7)`.
  /// Frames outside `lib/features/` (Flutter, Riverpod, Dio, core) never match.
  static final RegExp _frame = RegExp(
    r'^#\d+\s+(.+?) \((package:tenms/features/[^)]+?\.dart):(\d+)(?::\d+)?\)$',
  );

  static ApiCallSite fromStackTrace(StackTrace trace) {
    String? controller;
    String? useCase;
    String? repository;
    String? datasource;

    for (final line in trace.toString().split('\n')) {
      final match = _frame.firstMatch(line.trim());
      if (match == null) continue;

      final method = match.group(1)!.replaceAll('.<anonymous closure>', '');
      final path = match.group(2)!;
      final location = '$method ($path:${match.group(3)})';

      if (path.contains('/presentation/providers/')) {
        controller ??= location;
      } else if (path.contains('/domain/usecases/')) {
        useCase ??= location;
      } else if (path.contains('/data/repositories/')) {
        repository ??= location;
      } else if (path.contains('/data/datasources/')) {
        datasource ??= location;
      }
    }

    return ApiCallSite(
      controller: controller,
      useCase: useCase,
      repository: repository,
      datasource: datasource,
    );
  }

  /// The four 📍 lines printed at the top of every API log.
  String describe() =>
      '📍 Controller: ${controller ?? '—'}\n'
      '📍 Use case:   ${useCase ?? '—'}\n'
      '📍 Repository: ${repository ?? '—'}\n'
      '📍 Datasource: ${datasource ?? '—'}';
}
