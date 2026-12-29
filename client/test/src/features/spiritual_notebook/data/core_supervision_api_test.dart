import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  group('CoreSupervisionApi', () {
    const cohortId = 'cohort/1?x#y';
    const personRef = 'core:a b/c';
    const opId = 'op-1';
    const encouragePath = '/v1/cohorts/cohort%2F1%3Fx%23y/encourage';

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

    test('an id holding /, ? or # stays one path segment', () async {
      server.reply('/v1/people/core:a%20b%2Fc/summary', [
        const FakeCoreReply(200, {}),
      ]);

      await api.getPersonSummary(personRef);

      expect(server.requests.single.uri.pathSegments, [
        'v1',
        'people',
        personRef,
        'summary',
      ]);
    });

    test(
      'encouraging chosen people sends their refs and no all_needing',
      () async {
        server.reply(encouragePath, [const FakeCoreReply(200, {})]);

        await api.encourage(
          cohortId: cohortId,
          opId: opId,
          personRefs: const [personRef],
          text: ' ربنا معاك ',
        );

        expect(server.requests.single.data, {
          'op_id': opId,
          'person_refs': [personRef],
          'text': 'ربنا معاك',
        });
      },
    );

    test(
      'encouraging everyone who needs it sends all_needing and no refs',
      () async {
        server.reply(encouragePath, [const FakeCoreReply(200, {})]);

        await api.encourage(
          cohortId: cohortId,
          opId: opId,
          allNeeding: true,
          personRefs: const [personRef],
        );

        expect(server.requests.single.data, {
          'op_id': opId,
          'all_needing': true,
        });
      },
    );

    test('rejecting an edit request sends the trimmed reason', () async {
      server.reply('/v1/edit-requests/er-1/reject', [
        const FakeCoreReply(200, {}),
      ]);

      await api.rejectEditRequest(
        requestId: 'er-1',
        opId: opId,
        reason: '  الاسم مش مظبوط ',
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'reason': 'الاسم مش مظبوط',
      });
    });

    test('a book is added with its stages and the push text', () async {
      server.reply('/v1/library/books', [const FakeCoreReply(200, {})]);

      await api.addLibraryBook(
        opId: opId,
        book: const AddBookSheetResult(
          title: 'بستان الرهبان',
          driveUrl: 'https://drive.google.com/file/d/1Ab/view',
          stages: {LibraryStage.prep, LibraryStage.servant},
          notify: true,
          notifyText: 'كتاب جميل للصوم',
        ),
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'title': 'بستان الرهبان',
        'drive_url': 'https://drive.google.com/file/d/1Ab/view',
        'stages': ['prep', 'servant'],
        'notify': true,
        'notify_text': 'كتاب جميل للصوم',
      });
    });

    test('approving all says how many the Core approved, none when it does '
        'not say', () async {
      const path = '/v1/cohorts/cohort-1/link-requests/approve-all';
      server.reply(path, [
        const FakeCoreReply(200, {'approved': 3}),
        const FakeCoreReply(200, {}),
      ]);

      expect(
        await api.approveAllLinkRequests(cohortId: 'cohort-1', opId: opId),
        3,
      );
      expect(
        await api.approveAllLinkRequests(cohortId: 'cohort-1', opId: opId),
        0,
      );
    });

    test('the points board asks for the period and the study year', () async {
      server.reply('/v1/leaderboard', [const FakeCoreReply(200, {})]);

      await api.getLeaderboard(period: LeaderboardPeriod.month, studyYear: 8);

      expect(server.requests.single.uri.queryParameters, {
        'period': 'month',
        'study_year': '8',
      });
    });
  });
}
