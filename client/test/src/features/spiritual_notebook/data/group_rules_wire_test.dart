import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

/// Pins the group rules' wire shapes (spec 4 of the group rules design):
/// what the app reads, and what it writes back.
void main() {
  const cohortId = 'cohort-1';
  const ruleId = 'rule-1';
  const opId = 'op-1';
  const rulesPath = '/v1/cohorts/$cohortId/rules';
  const startsOn = '2026-12-13';
  const endsOn = '2027-01-10';
  const acts = ReadingSpec(
    book: 'ACT',
    bookName: 'أعمال الرسل',
    fromChapter: 1,
    toChapter: 28,
  );
  const classSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: cohortId,
    cohortName: 'أولى إعدادي',
    ruleId: ruleId,
    setByName: 'أبونا بيشوي',
  );
  const actsItem = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 1,
    core: false,
    reading: acts,
    source: classSource,
  );
  const freeItem = RuleItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'زيارة مريض',
  );
  const bibleItem = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
  );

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

  group('Reading group rules', () {
    test('the rules of a cohort are read with their versions, skipping an '
        'audience this version does not know', () async {
      server.reply(rulesPath, [
        FakeCoreReply(
          200,
          jsonDecode('''
            { "items": [ { "id": "rule-1", "cohort_id": "cohort-1",
              "cohort_name": "أولى إعدادي", "audiences": ["members", "guests"],
              "mode": "add", "starts_on": "2026-12-13", "ends_on": "2027-01-10",
              "can_edit": true, "set_by_name": "أبونا بيشوي", "reaches": 28,
              "current": { "effective_date": "2026-12-13", "weekdays": [
                { "weekday": 0, "items": [ { "key": "r_0000abcd", "type": "count",
                  "target": 1, "core": false,
                  "reading": { "book": "ACT", "book_name": "أعمال الرسل",
                               "from_chapter": 1, "to_chapter": 28 },
                  "source": { "kind": "cohort", "cohort_id": "cohort-1",
                              "cohort_name": "أولى إعدادي", "rule_id": "rule-1",
                              "set_by_name": "أبونا بيشوي" } } ] } ] },
              "next": null } ] }
            '''),
        ),
      ]);

      expect((await api.getCohortRules(cohortId)).rules, const [
        GroupRule(
          id: ruleId,
          cohortId: cohortId,
          cohortName: 'أولى إعدادي',
          audiences: [GroupAudience.members],
          mode: GroupRuleMode.add,
          startsOn: startsOn,
          endsOn: endsOn,
          canEdit: true,
          setByName: 'أبونا بيشوي',
          reaches: 28,
          current: GroupRuleVersion(
            effectiveDate: startsOn,
            weekdays: [
              RuleWeekday(weekday: 0, items: [actsItem]),
            ],
          ),
        ),
      ]);
    });

    test(
      'the items a rule on the cohort may hold are read with the rules',
      () async {
        server.reply(rulesPath, [
          FakeCoreReply(
            200,
            jsonDecode('''
            { "items": [], "offered": [
              { "key": "bible", "type": "count", "target": 2, "core": true },
              { "key": "prayer_prime", "type": "check", "target": 1,
                "core": true } ] }
            '''),
          ),
        ]);

        expect((await api.getCohortRules(cohortId)).offered, const [
          RuleItem(
            key: 'bible',
            type: CoreItemType.count,
            target: 2,
            core: true,
          ),
          RuleItem(
            key: 'prayer_prime',
            type: CoreItemType.check,
            target: 1,
            core: true,
          ),
        ]);
      },
    );

    test('asking for the ended rules too says so', () async {
      server.reply(rulesPath, [
        const FakeCoreReply(200, {'items': []}),
      ]);

      await api.getCohortRules(cohortId, includeEnded: true);

      expect(server.requests.single.uri.queryParameters, {
        'include_ended': 'true',
      });
    });

    test('the books of the Bible are read with their testament', () async {
      server.reply('/v1/bible/books', [
        FakeCoreReply(
          200,
          jsonDecode('''
            { "items": [ { "code": "ACT", "name": "أعمال الرسل",
                           "chapters": 28, "testament": "new" } ] }
            '''),
        ),
      ]);

      expect(await api.getBibleBooks(), const [
        BibleBook(
          code: 'ACT',
          name: 'أعمال الرسل',
          chapters: 28,
          testament: BibleTestament.newTestament,
        ),
      ]);
    });

    test('the books of the Bible are asked of the Core once', () async {
      server.reply('/v1/bible/books', [
        const FakeCoreReply(200, {
          'items': [
            {'code': 'ACT', 'name': 'أعمال الرسل', 'chapters': 28},
          ],
        }),
      ]);

      await api.getBibleBooks();
      await api.getBibleBooks();

      expect(server.requestsTo('/v1/bible/books'), hasLength(1));
    });
  });

  group('Writing group rules', () {
    const weekdays = [
      RuleWeekday(weekday: 0, items: [bibleItem, freeItem, actsItem]),
    ];
    const weekdaysOnWire = [
      {
        'weekday': 0,
        'items': [
          {'key': 'bible', 'target': 3},
          {
            'key': 'c_0a1b2c3d',
            'target': 1,
            'custom': {'title': 'زيارة مريض', 'type': 'check'},
          },
          {
            'key': 'r_0000abcd',
            'target': 1,
            'reading': {'book': 'ACT', 'from_chapter': 1, 'to_chapter': 28},
          },
        ],
      },
    ];

    test('a new rule sends who it is for, its dates and its items', () async {
      server.reply(rulesPath, [const FakeCoreReply(200, {})]);

      await api.createCohortRule(
        cohortId: cohortId,
        opId: opId,
        audiences: const [GroupAudience.members, GroupAudience.servants],
        mode: GroupRuleMode.replace,
        startsOn: startsOn,
        endsOn: endsOn,
        weekdays: weekdays,
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'audiences': ['members', 'servants'],
        'mode': 'replace',
        'starts_on': startsOn,
        'ends_on': endsOn,
        'weekdays': weekdaysOnWire,
      });
    });

    test('a new rule with no end sends no ends_on', () async {
      server.reply(rulesPath, [const FakeCoreReply(200, {})]);

      await api.createCohortRule(
        cohortId: cohortId,
        opId: opId,
        audiences: const [GroupAudience.members],
        mode: GroupRuleMode.add,
        startsOn: startsOn,
        weekdays: const [],
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'audiences': ['members'],
        'mode': 'add',
        'starts_on': startsOn,
        'weekdays': <Object>[],
      });
    });

    test(
      'editing a rule with a new end puts its version and the end',
      () async {
        server.reply('$rulesPath/$ruleId', [const FakeCoreReply(200, {})]);

        await api.editCohortRule(
          cohortId: cohortId,
          ruleId: ruleId,
          opId: opId,
          effectiveDate: startsOn,
          endsOn: const SetEndsOn(endsOn),
          weekdays: weekdays,
        );

        final request = server.requests.single;

        expect(request.method, 'PUT');
        expect(request.data, {
          'op_id': opId,
          'effective_date': startsOn,
          'ends_on': endsOn,
          'weekdays': weekdaysOnWire,
        });
      },
    );

    test('editing a rule with another kind sends its mode', () async {
      server.reply('$rulesPath/$ruleId', [const FakeCoreReply(200, {})]);

      await api.editCohortRule(
        cohortId: cohortId,
        ruleId: ruleId,
        opId: opId,
        effectiveDate: startsOn,
        weekdays: weekdays,
        mode: GroupRuleMode.replace,
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'effective_date': startsOn,
        'mode': 'replace',
        'weekdays': weekdaysOnWire,
      });
    });

    test('editing a rule that keeps its end and its kind sends neither '
        'ends_on nor mode', () async {
      server.reply('$rulesPath/$ruleId', [const FakeCoreReply(200, {})]);

      await api.editCohortRule(
        cohortId: cohortId,
        ruleId: ruleId,
        opId: opId,
        effectiveDate: startsOn,
        weekdays: weekdays,
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'effective_date': startsOn,
        'weekdays': weekdaysOnWire,
      });
    });

    test('editing a dated rule to stay open sends a null ends_on', () async {
      server.reply('$rulesPath/$ruleId', [const FakeCoreReply(200, {})]);

      await api.editCohortRule(
        cohortId: cohortId,
        ruleId: ruleId,
        opId: opId,
        effectiveDate: startsOn,
        endsOn: const ClearEndsOn(),
        weekdays: weekdays,
      );

      expect(server.requests.single.data, {
        'op_id': opId,
        'effective_date': startsOn,
        'ends_on': null,
        'weekdays': weekdaysOnWire,
      });
    });

    test('ending a rule sends its last day', () async {
      server.reply('$rulesPath/$ruleId/end', [const FakeCoreReply(200, {})]);

      await api.endCohortRule(
        cohortId: cohortId,
        ruleId: ruleId,
        opId: opId,
        endsOn: endsOn,
      );

      expect(server.requests.single.data, {'op_id': opId, 'ends_on': endsOn});
    });

    test('a written rule is read back from the answer', () async {
      server.reply('$rulesPath/$ruleId/end', [
        FakeCoreReply(
          200,
          jsonDecode('''
            { "id": "rule-1", "cohort_id": "cohort-1", "cohort_name": "أولى إعدادي",
              "audiences": ["servants"], "mode": "replace", "starts_on": "2026-12-13",
              "ends_on": "2027-01-10", "can_edit": false, "reaches": 4,
              "current": { "effective_date": "2026-12-13", "weekdays": [] },
              "next": { "effective_date": "2026-12-15", "weekdays": [] } }
            '''),
        ),
      ]);

      final rule = await api.endCohortRule(
        cohortId: cohortId,
        ruleId: ruleId,
        opId: opId,
        endsOn: endsOn,
      );

      expect(
        rule.next,
        const GroupRuleVersion(effectiveDate: '2026-12-15', weekdays: []),
      );
    });

    test('each version is read with its own kind and who set it', () async {
      server.reply('$rulesPath/$ruleId/end', [
        FakeCoreReply(
          200,
          jsonDecode('''
            { "id": "rule-1", "mode": "replace",
              "current": { "effective_date": "2026-12-13", "weekdays": [],
                           "mode": "add", "set_by_name": "أبونا بيشوي" },
              "next": { "effective_date": "2026-12-15", "weekdays": [],
                        "mode": "replace", "set_by_name": "أستاذ مينا" } }
            '''),
        ),
      ]);

      final rule = await api.endCohortRule(
        cohortId: cohortId,
        ruleId: ruleId,
        opId: opId,
        endsOn: endsOn,
      );

      expect(
        rule.current,
        const GroupRuleVersion(
          effectiveDate: '2026-12-13',
          weekdays: [],
          mode: GroupRuleMode.add,
          setByName: 'أبونا بيشوي',
        ),
      );
    });
  });
}
