import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_core_server.dart';

/// What the Core receives from CoreSupervisionApi (church-admin.md §A5-§A12).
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
          config: CoreApiConfig(
            baseUri: Uri.parse('https://core.example.test'),
          ),
        ),
      );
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
        title: 'بستان الرهبان',
        driveUrl: 'https://drive.google.com/file/d/1Ab/view',
        stages: const ['prep', 'servant'],
        notify: true,
        notifyText: 'كتاب جميل للصوم',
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
