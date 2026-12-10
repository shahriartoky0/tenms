import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/network/api_call_site.dart';

void main() {
  const fullTrace = '''
#0      BaseRemoteDataSource.callApi (package:tenms/core/base/base_remote_datasource.dart:26:33)
#1      NoticesRemoteDataSource.fetchNotices (package:tenms/features/notices/data/datasources/notices_remote_data_source.dart:23:28)
#2      NoticesRepositoryImpl.getNotices.<anonymous closure> (package:tenms/features/notices/data/repositories/notices_repository_impl.dart:34:37)
#3      guard (package:tenms/core/error/guard.dart:84:24)
#4      NoticesRepositoryImpl.getNotices (package:tenms/features/notices/data/repositories/notices_repository_impl.dart:31:7)
#5      GetNotices.call (package:tenms/features/notices/domain/usecases/get_notices.dart:105:19)
#6      NoticesController.build (package:tenms/features/notices/presentation/providers/notices_controller.dart:38:38)
#7      AsyncNotifierProviderElement.create (package:riverpod/src/async_notifier/base.dart:281:29)
#8      _rootRun (dart:async/zone.dart:1525:13)
''';

  test('fills one frame per layer, first match wins, closures stripped', () {
    final site = ApiCallSite.fromStackTrace(StackTrace.fromString(fullTrace));

    expect(
      site.datasource,
      'NoticesRemoteDataSource.fetchNotices '
      '(package:tenms/features/notices/data/datasources/notices_remote_data_source.dart:23)',
    );
    expect(
      site.repository,
      'NoticesRepositoryImpl.getNotices '
      '(package:tenms/features/notices/data/repositories/notices_repository_impl.dart:34)',
    );
    expect(
      site.useCase,
      'GetNotices.call '
      '(package:tenms/features/notices/domain/usecases/get_notices.dart:105)',
    );
    expect(
      site.controller,
      'NoticesController.build '
      '(package:tenms/features/notices/presentation/providers/notices_controller.dart:38)',
    );
  });

  test('frames outside lib/features never match', () {
    final site = ApiCallSite.fromStackTrace(
      StackTrace.fromString(
        '#0      BaseRemoteDataSource.callApi (package:tenms/core/base/base_remote_datasource.dart:26:33)\n'
        '#1      Dio.get (package:dio/src/dio_mixin.dart:60:12)\n',
      ),
    );

    expect(site.controller, isNull);
    expect(site.useCase, isNull);
    expect(site.repository, isNull);
    expect(site.datasource, isNull);
  });

  test('describe() prints a dash for a missing layer', () {
    const site = ApiCallSite(
      datasource: 'A.b (package:tenms/features/x.dart:1)',
    );

    expect(
      site.describe(),
      '📍 Controller: —\n'
      '📍 Use case:   —\n'
      '📍 Repository: —\n'
      '📍 Datasource: A.b (package:tenms/features/x.dart:1)',
    );
  });
}
