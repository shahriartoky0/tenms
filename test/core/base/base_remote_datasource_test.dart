import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:tenms/core/base/base_remote_datasource.dart';
import 'package:tenms/core/network/exceptions/exceptions.dart';
import 'package:tenms/features/notices/data/datasources/notices_remote_data_source.dart';

/// Answers every request with [status] + [body], or throws [error].
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter({this.status = 200, this.body = const {}, this.error});

  final int status;
  final Object body;
  final DioExceptionType? error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (error != null) {
      throw DioException(requestOptions: options, type: error!);
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Keeps only the message, so assertions read the dump as written.
class _MessageOnly extends LogPrinter {
  @override
  List<String> log(LogEvent event) => ['${event.message}'];
}

class _TestDataSource extends BaseRemoteDataSource {
  _TestDataSource(super.dio, super.logger);

  Future<Response<Object?>> send() => callApi(
    dio.post<Object?>(
      '/echo',
      data: {
        'name': 'Rahim',
        'credentials': {'password': 'hunter2'},
      },
      options: Options(headers: {'Authorization': 'Bearer secret-token'}),
    ),
  );
}

void main() {
  late MemoryOutput output;
  late Logger logger;

  Dio dioWith(_StubAdapter adapter) =>
      Dio(BaseOptions(baseUrl: 'https://api.test.invalid'))
        ..httpClientAdapter = adapter;

  String logged() =>
      output.buffer.map((e) => e.lines.join('\n')).join('\n---\n');

  setUp(() {
    output = MemoryOutput();
    logger = Logger(
      filter: ProductionFilter(),
      level: Level.trace,
      printer: _MessageOnly(),
      output: output,
    );
  });

  test('a 2xx call logs one ✅ dump with secrets redacted', () async {
    final api = _TestDataSource(
      dioWith(
        _StubAdapter(
          body: {
            'ok': true,
            'session': {'access_token': 'abc123'},
          },
        ),
      ),
      logger,
    );

    await api.send();

    final log = logged();
    expect(output.buffer, hasLength(1));
    expect(log, contains('✅==================== API Response'));
    expect(log, contains('➡️ URL: https://api.test.invalid/echo'));
    expect(log, contains('➡️ Method: POST'));
    expect(log, contains('➡️ Status: 200'));
    expect(log, contains('➡️ Duration: '));
    expect(log, contains('"name":"Rahim"'));
    expect(log, contains('"password":"***"'));
    expect(log, contains('"access_token":"***"'));
    expect(log, contains('Authorization: ***'));
    expect(log, isNot(contains('secret-token')));
    expect(log, isNot(contains('hunter2')));
    expect(log, isNot(contains('abc123')));
  });

  test('a 404 logs the ❌ dump and throws NotFoundException', () async {
    final api = _TestDataSource(
      dioWith(_StubAdapter(status: 404, body: {'message': 'Not here'})),
      logger,
    );

    await expectLater(
      api.send(),
      throwsA(
        isA<NotFoundException>().having(
          (e) => e.message,
          'message',
          'Not here',
        ),
      ),
    );
    final log = logged();
    expect(log, contains('❌==================== API Error'));
    expect(log, contains('➡️ Status: 404'));
    expect(log, contains('"message":"Not here"'));
  });

  test(
    'a connection error logs the ❌ dump and throws NetworkException',
    () async {
      final api = _TestDataSource(
        dioWith(_StubAdapter(error: DioExceptionType.connectionError)),
        logger,
      );

      await expectLater(api.send(), throwsA(isA<NetworkException>()));
      expect(logged(), contains('❌==================== API Error'));
      expect(logged(), contains('➡️ Status: null'));
    },
  );

  test('the 📍 lines name the feature datasource that made the call', () async {
    final api = NoticesRemoteDataSource(
      dioWith(_StubAdapter(body: {'id': 'n_001', 'is_read': true})),
      logger,
    );

    await api.markRead('n_001');

    final log = logged();
    expect(
      log,
      contains(
        '📍 Datasource: NoticesRemoteDataSource._setRead '
        '(package:tenms/features/notices/data/datasources/notices_remote_data_source.dart:',
      ),
    );
    // Called straight from the test: no controller, use case or repository.
    expect(log, contains('📍 Controller: —'));
    expect(log, contains('📍 Repository: —'));
  });
}
