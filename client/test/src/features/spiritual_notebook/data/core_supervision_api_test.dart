import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  group('CoreSupervisionApi', () {
    late FakeCoreServer server;
    late CoreSupervisionApi api;

    setUp(() {
      server = FakeCoreServer();
      api = CoreSupervisionApi(
        http: CoreHttpClient(
          dio: Dio()..httpClientAdapter = server,
          config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
        ),
      );
    });

    test('the cohorts are read from the items the Core answers', () async {
      server.reply('/v1/cohorts', [
        const FakeCoreReply(200, {
          'items': [
            {
              'id': 'cohort-class-1',
              'ref': 'class-1',
              'name': 'فصل أولى إعدادي',
              'kind': 'class',
            },
          ],
        }),
      ]);

      expect(await api.getCohorts(), const [
        CoreCohort(
          id: 'cohort-class-1',
          ref: 'class-1',
          name: 'فصل أولى إعدادي',
          kind: CoreCohortKind.classCohort,
          deleted: false,
        ),
      ]);
    });

    test('items the Core answers that are not a list read as none', () async {
      server.reply('/v1/cohorts', [
        const FakeCoreReply(200, {'items': 'none'}),
      ]);

      expect(await api.getCohorts(), isEmpty);
    });
  });
}
