import 'dart:convert';

import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

/// Pins what the app reads of group rules and the book list (spec 4 of the
/// group rules design).
void main() {
  const cohortId = 'cohort-1';
  const ruleId = 'rule-1';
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
  late FakeCoreServer server;
  late CoreGroupRulesApi api;

  setUp(() {
    server = FakeCoreServer();
    api = CoreGroupRulesApi(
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
}
