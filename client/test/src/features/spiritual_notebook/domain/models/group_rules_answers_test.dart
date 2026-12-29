import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_rules.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reaching_group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Group rule answers', () {
    test('a rule the Core answers with no fields adds nothing, reaches no one '
        'and may not be edited', () {
      expect(
        GroupRule.fromJson(const {}),
        const GroupRule(
          id: '',
          cohortId: '',
          cohortName: '',
          audiences: [],
          mode: GroupRuleMode.add,
          startsOn: '',
          canEdit: false,
          reaches: 0,
          current: GroupRuleVersion(effectiveDate: '', weekdays: []),
        ),
      );
    });

    test('a rule whose audiences and versions have the wrong shape is for no '
        'one and has no items', () {
      final rule = GroupRule.fromJson(const {
        'audiences': 'members',
        'current': 'today',
        'next': ['tomorrow'],
      });

      expect(rule.audiences, isEmpty);
      expect(
        rule.current,
        const GroupRuleVersion(effectiveDate: '', weekdays: []),
      );
      expect(rule.next, isNull);
    });

    test('audiences read in the order sent, skipping what is not one', () {
      expect(
        GroupRule.fromJson(const {
          'audiences': ['servants', null, 7, 'guests', 'members'],
        }).audiences,
        [GroupAudience.servants, GroupAudience.members],
      );
    });

    test('a rule of a kind this version does not know adds its items', () {
      expect(
        GroupRule.fromJson(const {'mode': 'merge'}).mode,
        GroupRuleMode.add,
      );
      expect(
        ReachingGroupRule.fromJson(const {'mode': 'merge'}).mode,
        GroupRuleMode.add,
      );
    });

    test('a version that does not say its kind has none, and one of a kind '
        'this version does not know adds its items', () {
      expect(GroupRuleVersion.fromJson(const {}).mode, isNull);
      expect(
        GroupRuleVersion.fromJson(const {'mode': 'merge'}).mode,
        GroupRuleMode.add,
      );
    });

    test('the days of a version that are not objects are skipped, and days of '
        'the wrong shape read as none', () {
      expect(
        GroupRuleVersion.fromJson(const {
          'weekdays': [
            'sunday',
            {'weekday': 2},
          ],
        }).weekdays,
        const [RuleWeekday(weekday: 2, items: [])],
      );
      expect(
        GroupRuleVersion.fromJson(const {'weekdays': 'sunday'}).weekdays,
        isEmpty,
      );
    });

    test("a cohort's rules and offered items that are not objects are "
        'skipped', () {
      final read = CohortRules.fromJson(const {
        'items': ['rule-1'],
        'offered': [
          'bible',
          {'key': 'bible', 'core': true},
        ],
      });

      expect(read.rules, isEmpty);
      expect(read.offered, const [
        RuleItem(key: 'bible', type: CoreItemType.check, target: 1, core: true),
      ]);
    });

    test("a cohort's rules and offered items of the wrong shape read as no "
        'rules and no offered items', () {
      expect(
        CohortRules.fromJson(const {'items': 'rule-1', 'offered': 'bible'}),
        const CohortRules(rules: [], offered: []),
      );
      expect(
        CohortRules.fromJson(const {}),
        const CohortRules(rules: [], offered: []),
      );
    });

    test('a rule that reaches a person and has no fields adds nothing', () {
      expect(
        ReachingGroupRule.fromJson(const {}),
        const ReachingGroupRule(
          id: '',
          mode: GroupRuleMode.add,
          cohortName: '',
          startsOn: '',
        ),
      );
    });

    test('an item that comes from nowhere this version knows is of the '
        'program', () {
      expect(
        ItemSource.fromJson(const {}),
        const ItemSource(kind: RuleSource.program),
      );
      expect(
        ItemSource.fromJson(const {'kind': 'diocese'}),
        const ItemSource(kind: RuleSource.program),
      );
    });

    test('a book with no fields has one chapter and is of the Old '
        'Testament', () {
      const unnamed = BibleBook(
        code: '',
        name: '',
        chapters: 1,
        testament: BibleTestament.oldTestament,
      );

      expect(BibleBook.fromJson(const {}), unnamed);
      expect(BibleBook.fromJson(const {'testament': 'apocrypha'}), unnamed);
    });

    test('a reading with no fields is of one chapter and no book', () {
      expect(
        ReadingSpec.fromJson(const {}),
        const ReadingSpec(book: '', fromChapter: 1, toChapter: 1),
      );
    });

    test('a reading with no first day is written without one, and never '
        'with the name of its book', () {
      const reading = ReadingSpec(
        book: 'ACT',
        bookName: 'أعمال الرسل',
        fromChapter: 1,
        toChapter: 28,
      );

      expect(reading.toWriteJson(), {
        'book': reading.book,
        'from_chapter': reading.fromChapter,
        'to_chapter': reading.toChapter,
      });
    });

    test('an item whose reading and sources are not objects has none', () {
      const misshapen = {'reading': 'ACT', 'source': 'cohort', 'raised_by': 9};
      final ruleItem = RuleItem.fromJson(misshapen);
      final dayItem = DayItem.fromJson(misshapen);

      expect(
        (ruleItem.reading, ruleItem.source, ruleItem.raisedBy),
        (null, null, null),
      );
      expect(
        (dayItem.reading, dayItem.source, dayItem.raisedBy),
        (null, null, null),
      );
    });
  });
}
