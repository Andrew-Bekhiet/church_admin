import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  group('CoreNotebookApi', () {
    const programId = 'program-1';
    const programPath = '/v1/programs/$programId';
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

    late FakeCoreServer server;
    late CoreNotebookApi api;

    setUp(() {
      server = FakeCoreServer();
      api = CoreNotebookApi(
        http: CoreHttpClient(
          dio: Dio()..httpClientAdapter = server,
          config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
        ),
      );
    });

    test('the profiles are read from the items the Core answers', () async {
      server.reply('/v1/profiles', [
        const FakeCoreReply(200, {
          'items': [
            {
              'id': 'profile-1',
              'display_name': 'خادم تجريبي',
              'role': 'self',
              'features': ['notebook'],
            },
          ],
        }),
      ]);

      expect(await api.getProfiles(), const [
        CoreProfile(
          id: 'profile-1',
          displayName: 'خادم تجريبي',
          role: CoreProfileRole.self,
          features: {CoreFeature.notebook},
          pinProtected: false,
        ),
      ]);
    });

    test('an entry of the items that is not an object is skipped', () async {
      const profileJson = {
        'id': 'profile-1',
        'display_name': 'خادم تجريبي',
        'role': 'self',
      };
      server.reply('/v1/profiles', [
        const FakeCoreReply(200, {
          'items': [profileJson, 'not a profile'],
        }),
      ]);

      expect(await api.getProfiles(), const [
        CoreProfile(
          id: 'profile-1',
          displayName: 'خادم تجريبي',
          role: CoreProfileRole.self,
          features: {},
          pinProtected: false,
        ),
      ]);
    });

    test(
      'a program asked again carries its ETag, and a 304 answers the cached '
      'program',
      () async {
        server.reply(programPath, [
          const FakeCoreReply(200, programBody, {'etag': etag}),
          const FakeCoreReply(304),
        ]);

        final first = await api.getProgram(programId);
        final second = await api.getProgram(programId);

        expect(server.requests.first.headers['If-None-Match'], isNull);
        expect(server.requests.last.headers['If-None-Match'], etag);
        expect(second, first);
        expect(second.levels.names, ['المستوى الأول']);
      },
    );

    test(
      'a program answered without an ETag is asked for in full again',
      () async {
        server.reply(programPath, [const FakeCoreReply(200, programBody)]);

        await api.getProgram(programId);
        await api.getProgram(programId);

        expect(server.requests.last.headers['If-None-Match'], isNull);
      },
    );
  });
}
