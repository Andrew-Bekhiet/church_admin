import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  group('CoreNotebookApi', () {
    const programId = 'program-1';
    const programPath = '/v1/programs/$programId';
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

    test('a reminder entry that is not an object is skipped', () async {
      const reminderJson = {'key': 'prayer_prime', 'enabled': true};
      server.reply('/v1/profiles/profile-1/item-reminders', [
        const FakeCoreReply(200, {
          'items': [reminderJson, 'not a reminder'],
        }),
      ]);

      final reminders = await api.getItemReminders('profile-1');

      expect(reminders, [ItemReminder.fromJson(reminderJson)]);
    });

    test(
      'followers the Core answers that are not a list read as none',
      () async {
        server.reply('/v1/profiles/profile-1/followers', [
          const FakeCoreReply(200, {'items': 'none'}),
        ]);

        expect(await api.getFollowers('profile-1'), isEmpty);
      },
    );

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

    test('ids in a path are percent-encoded', () async {
      server.reply('/v1/profiles/core:a%20b%2Fc/followers', [
        const FakeCoreReply(200, {'items': []}),
      ]);

      await api.getFollowers(profileId);

      expect(
        server.requests.single.uri.pathSegments,
        ['v1', 'profiles', profileId, 'followers'],
      );
      expect(server.requests.single.uri.path, contains('core:a%20b%2Fc'));
    });

    test(
      'a queued mark is sent with the op_id of the tap that made it',
      () async {
        final mark = QueuedMark(
          opId: 'op-tap',
          profileId: 'profile-1',
          day: '2026-12-01',
          item: 'bible',
          value: 2,
          createdAt: DateTime.utc(2026, 12, 1, 9),
        );

        server.reply('/v1/profiles/profile-1/days/2026-12-01/marks', [
          const FakeCoreReply(200, {'day': '2026-12-01'}),
        ]);

        await api.sendQueuedMark(mark);

        final request = server.requests.single;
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

  group('CoreNotebookApi, own items', () {
    const path = '/v1/profiles/profile-1/own-rule';
    const emptyOwnItems = FakeCoreReply(200, {
      'available': true,
      'effective_date': '2026-12-22',
      'weekdays': [],
      'offered_items': [],
    });

    late FakeCoreServer server;
    late CoreNotebookApi api;

    setUp(() {
      server = FakeCoreServer();
      api = CoreNotebookApi(http: server.httpClient);
    });

    test('his own items is read', () async {
      server.reply(path, [emptyOwnItems]);

      final items = await api.getOwnItems('profile-1');

      expect(items.isAvailable, isTrue);
      expect(items.effectiveDate, '2026-12-22');
    });

    test('his own items is sent as seven weekdays', () async {
      server.reply(path, [emptyOwnItems]);
      const standing = RuleItem(
        key: 'q_00000001',
        type: CoreItemType.check,
        target: 1,
        core: false,
        question: RuleQuestion(
          text: 'إيه أكتر آية أثّرت فيك النهارده؟',
          answerKind: AnswerKind.verseText,
          visibility: AnswerVisibility.private,
          countsInPoints: false,
        ),
      );

      await api.setOwnItems(
        profileId: 'profile-1',
        opId: 'op-1',
        effectiveDate: '2026-12-22',
        weekdays: const [
          RuleWeekday(weekday: 2, items: [standing]),
        ],
      );

      final request = server.requestsTo(path).single;
      expect(request.method, 'PUT');
      expect(request.data, {
        'op_id': 'op-1',
        'effective_date': '2026-12-22',
        'weekdays': [
          {'weekday': 0, 'items': <Json>[]},
          {'weekday': 1, 'items': <Json>[]},
          {
            'weekday': 2,
            'items': [
              {
                'key': 'q_00000001',
                'target': 1,
                'question': {
                  'visibility': 'private',
                  'counts_in_points': false,
                },
              },
            ],
          },
          {'weekday': 3, 'items': <Json>[]},
          {'weekday': 4, 'items': <Json>[]},
          {'weekday': 5, 'items': <Json>[]},
          {'weekday': 6, 'items': <Json>[]},
        ],
      });
    });
  });
}
