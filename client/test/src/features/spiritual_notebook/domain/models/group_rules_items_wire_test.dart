import 'dart:convert';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_rules.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reaching_group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pins the shapes the group rules add to items, rules and cohorts (spec 4
/// of the group rules design): what the app reads, and what it writes back.
void main() {
  const cohortId = 'cohort-1';
  const ruleId = 'rule-1';
  const startsOn = '2026-12-13';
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

  group('Group rules in items, rules and cohorts', () {
    test('a cohort reads whether the caller may set its rules', () {
      final cohort = CoreCohort.fromJson(
        jsonDecode('''
          { "id": "s-1", "ref": "svc:1", "name": "خدمة إعدادي", "kind": "service",
            "can_set_rule": true, "can_set_servants_rule": true }
          ''') as Map<String, dynamic>,
      );

      expect((cohort.canSetRule, cohort.canSetServantsRule), (true, true));
    });

    test("a cohort from today's Core may set no rule", () {
      final cohort = CoreCohort.fromJson(
        jsonDecode(
          '{ "id": "c-1", "ref": "cls:1", "name": "أولى", "kind": "class" }',
        ) as Map<String, dynamic>,
      );

      expect((cohort.canSetRule, cohort.canSetServantsRule), (false, false));
    });

    test('an item of a rule reads its reading and source', () {
      final item = RuleItem.fromJson(
        jsonDecode('''
          { "key": "r_0000abcd", "type": "count", "target": 1, "core": false,
            "reading": { "book": "ACT", "book_name": "أعمال الرسل",
                         "from_chapter": 1, "to_chapter": 28 },
            "source": { "kind": "cohort", "cohort_id": "cohort-1",
                        "cohort_name": "أولى إعدادي", "rule_id": "rule-1",
                        "set_by_name": "أبونا بيشوي" } }
          ''') as Map<String, dynamic>,
      );

      expect(item, actsItem);
    });

    test('an item of a rule reads the title of a free item', () {
      final item = RuleItem.fromJson(
        jsonDecode('''
          { "key": "c_0a1b2c3d", "type": "check", "target": 1, "core": false,
            "title": "زيارة مريض" }
          ''') as Map<String, dynamic>,
      );

      expect(item, freeItem);
    });

    test('an item of a day reads its title, reading and source', () {
      final item = DayItem.fromJson(
        jsonDecode('''
          { "key": "r_0000abcd", "type": "count", "target": 1, "value": 0,
            "core": false, "title": "قراية",
            "reading": { "book": "ACT", "book_name": "أعمال الرسل",
                         "from_chapter": 3, "to_chapter": 3 },
            "source": { "kind": "personal", "set_by_name": "أبونا بيشوي" } }
          ''') as Map<String, dynamic>,
      );

      expect(
        (item.title, item.reading, item.source),
        (
          'قراية',
          acts.copyWith(fromChapter: 3, toChapter: 3),
          const ItemSource(kind: RuleSource.personal, setByName: 'أبونا بيشوي'),
        ),
      );
    });

    test('marking an item of a day keeps its title, reading and source', () {
      const item = DayItem(
        key: 'r_0000abcd',
        type: CoreItemType.count,
        target: 1,
        value: 0,
        core: false,
        title: 'قراية',
        reading: acts,
        source: classSource,
      );

      final marked = item.copyWith(value: 1);

      expect(
        (marked.title, marked.reading, marked.source),
        (item.title, item.reading, item.source),
      );
    });

    test('an item of a rule a class raised reads its own target and the rule '
        'that raised it', () {
      final item = RuleItem.fromJson(
        jsonDecode('''
          { "key": "bible", "type": "count", "target": 9, "core": true,
            "source": { "kind": "personal" }, "own_target": 3,
            "raised_by": { "kind": "cohort", "cohort_id": "cohort-1",
                           "cohort_name": "أولى إعدادي", "rule_id": "rule-1",
                           "set_by_name": "أبونا بيشوي" } }
          ''') as Map<String, dynamic>,
      );

      expect((item.target, item.ownTarget, item.raisedBy), (9, 3, classSource));
    });

    test('an item of a day a class raised reads its own target and the rule '
        'that raised it', () {
      final item = DayItem.fromJson(
        jsonDecode('''
          { "key": "bible", "type": "count", "target": 9, "value": 0,
            "core": true, "source": { "kind": "program" }, "own_target": 2,
            "raised_by": { "kind": "cohort", "cohort_id": "cohort-1",
                           "cohort_name": "أولى إعدادي", "rule_id": "rule-1",
                           "set_by_name": "أبونا بيشوي" } }
          ''') as Map<String, dynamic>,
      );

      expect((item.target, item.ownTarget, item.raisedBy), (9, 2, classSource));
    });

    test("a cohort's rules with no offered items read as offering none", () {
      final read = CohortRules.fromJson(
        jsonDecode('{ "items": [] }') as Map<String, dynamic>,
      );

      expect(read.offered, isEmpty);
    });

    test("an item from today's Core has no title, reading or source", () {
      final item = RuleItem.fromJson(
        jsonDecode(
          '{ "key": "bible", "type": "count", "target": 3, "core": true }',
        ) as Map<String, dynamic>,
      );

      expect(item, bibleItem);
    });

    test("a member's rule reads where the full rule comes from and the group "
        'rules that reach him', () {
      final rule = RuleView.fromJson(
        jsonDecode('''
          { "source": "personal", "weekdays": [], "offered_items": [],
            "full_rule_source": { "kind": "cohort", "cohort_id": "cohort-1",
              "cohort_name": "أولى إعدادي", "rule_id": "rule-1",
              "set_by_name": "أبونا بيشوي" },
            "group_rules": [ { "id": "rule-1", "mode": "replace",
              "cohort_name": "أولى إعدادي", "starts_on": "2026-12-13",
              "ends_on": null } ] }
          ''') as Map<String, dynamic>,
      );

      expect(rule.fullRuleSource, classSource);
      expect(rule.groupRules, const [
        ReachingGroupRule(
          id: ruleId,
          mode: GroupRuleMode.replace,
          cohortName: 'أولى إعدادي',
          startsOn: startsOn,
        ),
      ]);
    });

    test("a member's rule from today's Core names no group rule", () {
      final rule = RuleView.fromJson(
        jsonDecode('{ "source": "program" }') as Map<String, dynamic>,
      );

      expect(rule.fullRuleSource, isNull);
      expect(rule.groupRules, isEmpty);
    });

    test('a reading read from a rule is written back with its start date', () {
      final weekday = RuleWeekday.fromJson(
        jsonDecode('''
          { "weekday": 0, "items": [ { "key": "r_0000abcd", "type": "count",
            "target": 1, "core": false,
            "reading": { "book": "ACT", "book_name": "أعمال الرسل",
                         "from_chapter": 1, "to_chapter": 28,
                         "start_date": "2026-12-13" } } ] }
          ''') as Map<String, dynamic>,
      );

      expect(weekday.toWriteJson(), {
        'weekday': 0,
        'items': [
          {
            'key': 'r_0000abcd',
            'target': 1,
            'reading': {
              'book': 'ACT',
              'from_chapter': 1,
              'to_chapter': 28,
              'start_date': startsOn,
            },
          },
        ],
      });
    });

    test('a reading of a day has no start date', () {
      final item = DayItem.fromJson(
        jsonDecode('''
          { "key": "r_0000abcd", "type": "count", "target": 1, "value": 0,
            "core": false,
            "reading": { "book": "ACT", "book_name": "أعمال الرسل",
                         "from_chapter": 3, "to_chapter": 3 } }
          ''') as Map<String, dynamic>,
      );

      expect(item.reading?.startDate, isNull);
    });
  });
}
