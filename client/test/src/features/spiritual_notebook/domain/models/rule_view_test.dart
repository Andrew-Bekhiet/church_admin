import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RuleView', () {
    test('reads every field of the rule the Core answers', () {
      final rule = RuleView.fromJson(const {
        'source': 'personal',
        'set_by': {'kind': 'account', 'name': 'أبونا بولس'},
        'effective_date': '2026-12-02',
        'weekdays': [
          {
            'weekday': 3,
            'items': [
              {'key': 'fasting'},
            ],
          },
        ],
        'offered_items': [
          {'key': 'bible', 'type': 'count', 'target': 3, 'core': true},
        ],
        'upcoming': {'source': 'program', 'effective_date': '2027-01-01'},
      });

      expect(
        rule,
        const RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          setByName: 'أبونا بولس',
          effectiveDate: '2026-12-02',
          weekdays: [
            RuleWeekday(
              weekday: 3,
              items: [
                RuleItem(
                  key: 'fasting',
                  type: CoreItemType.check,
                  target: 1,
                  core: false,
                ),
              ],
            ),
          ],
          offeredItems: [
            RuleItem(
              key: 'bible',
              type: CoreItemType.count,
              target: 3,
              core: true,
            ),
          ],
          upcoming: RuleView(
            source: RuleSource.program,
            setByKind: 'program',
            effectiveDate: '2027-01-01',
            weekdays: [],
            offeredItems: [],
          ),
        ),
      );
    });

    test("a rule the Core answers with no fields is the stage's own, with "
        'nothing in it and nothing upcoming', () {
      expect(
        RuleView.fromJson(const {}),
        const RuleView(
          source: RuleSource.program,
          setByKind: 'program',
          weekdays: [],
          offeredItems: [],
        ),
      );
    });

    test('a source this version does not know is the stage, and fields of '
        'the wrong shape read as none', () {
      final rule = RuleView.fromJson(const {
        'source': 'bishop',
        'set_by': 'account',
        'weekdays': [3, <String, dynamic>{}],
        'offered_items': 'bible',
        'upcoming': 'next week',
      });

      expect(
        rule,
        const RuleView(
          source: RuleSource.program,
          setByKind: 'program',
          weekdays: [RuleWeekday(weekday: 0, items: [])],
          offeredItems: [],
        ),
      );
    });

    test('a rule item of a type this version does not know counts', () {
      expect(
        RuleItem.fromJson(const {'type': 'minutes'}).type,
        CoreItemType.count,
      );
    });

    test("a weekday is written with each item's key and target alone", () {
      const weekday = RuleWeekday(
        weekday: 3,
        items: [
          RuleItem(
            key: 'bible',
            type: CoreItemType.count,
            target: 3,
            core: true,
          ),
        ],
      );

      expect(weekday.toWriteJson(), {
        'weekday': 3,
        'items': [
          {'key': 'bible', 'target': 3},
        ],
      });
    });
  });
}
