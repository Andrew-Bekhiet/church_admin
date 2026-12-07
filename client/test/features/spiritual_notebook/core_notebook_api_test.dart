import 'dart:convert';
import 'dart:typed_data';

import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

/// Answers each request with the next canned response and keeps what was
/// sent, so a test reads the request the Core would receive.
class FakeCoreAdapter implements HttpClientAdapter {
  final List<ResponseBody Function()> responses;
  final List<RequestOptions> requests = [];

  FakeCoreAdapter(this.responses);

  static ResponseBody json(
    Object body, {
    int statusCode = 200,
    Map<String, List<String>> headers = const {},
  }) => ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      ...headers,
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);

    return responses[requests.length - 1]();
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('CoreNotebookApi', () {
    final baseUri = Uri.parse('https://core.example.test');
    const programId = 'program-1';
    const profileId = 'core:a b/c';
    const etag = 'W/"v5"';
    const programBody = {
      'id': programId,
      'stage': 'servant',
      'levels': {
        'count': 8,
        'parts_per_level': 3,
        'days_per_part': 120,
        'names': ['المستوى الأول'],
      },
    };

    late MockCoreSessionManager sessionManager;

    CoreNotebookApi apiAnswering(FakeCoreAdapter adapter) => CoreNotebookApi(
      http: CoreHttpClient(
        dio: Dio()..httpClientAdapter = adapter,
        config: CoreApiConfig(baseUri: baseUri),
        sessionManager: sessionManager,
        appVersion: '1.0.0',
      ),
    );

    setUp(() {
      sessionManager = MockCoreSessionManager();
      when(
        () => sessionManager.validAccessToken(),
      ).thenAnswer((_) async => 'access-token');
    });

    test(
      'a program asked again carries its ETag, and a 304 answers the cached '
      'program',
      () async {
        final adapter = FakeCoreAdapter([
          () => FakeCoreAdapter.json(
            programBody,
            headers: {
              'etag': [etag],
            },
          ),
          () => ResponseBody.fromString('', 304),
        ]);
        final api = apiAnswering(adapter);

        final first = await api.getProgram(programId);
        final second = await api.getProgram(programId);

        expect(adapter.requests.first.headers['If-None-Match'], isNull);
        expect(adapter.requests.last.headers['If-None-Match'], etag);
        expect(second, first);
        expect(second.levels.names, ['المستوى الأول']);
      },
    );

    test(
      'a program answered without an ETag is asked for in full again',
      () async {
        final adapter = FakeCoreAdapter([
          () => FakeCoreAdapter.json(programBody),
          () => FakeCoreAdapter.json(programBody),
        ]);
        final api = apiAnswering(adapter);

        await api.getProgram(programId);
        await api.getProgram(programId);

        expect(adapter.requests.last.headers['If-None-Match'], isNull);
      },
    );

    test('ids in a path are percent-encoded', () async {
      final adapter = FakeCoreAdapter([
        () => FakeCoreAdapter.json(const {'items': []}),
      ]);

      await apiAnswering(adapter).getFollowers(profileId);

      expect(
        adapter.requests.single.uri.pathSegments,
        ['v1', 'profiles', profileId, 'followers'],
      );
      expect(adapter.requests.single.uri.path, contains('core:a%20b%2Fc'));
    });

    test(
      'a queued mark is sent with the op_id of the tap that made it',
      () async {
        final adapter = FakeCoreAdapter([
          () => FakeCoreAdapter.json(const {'day': '2026-12-01'}),
        ]);
        final mark = QueuedMark(
          opId: 'op-tap',
          profileId: 'profile-1',
          day: '2026-12-01',
          item: 'bible',
          value: 2,
          createdAt: DateTime.utc(2026, 12, 1, 9),
        );

        await apiAnswering(adapter).sendQueuedMark(mark);

        final request = adapter.requests.single;
        expect(
          request.uri.pathSegments,
          ['v1', 'profiles', mark.profileId, 'days', mark.day, 'marks'],
        );
        expect(request.data, {
          'op_id': mark.opId,
          'item': mark.item,
          'value': mark.value,
        });
      },
    );
  });
}
