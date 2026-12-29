import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_audiences_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_version_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  GroupRule ruleFor(
    List<GroupAudience> audiences, {
    String cohortName = 'فصل رابعة',
  }) => GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: cohortName,
    audiences: audiences,
    mode: GroupRuleMode.add,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: const GroupRuleVersion(effectiveDate: '2026-12-01', weekdays: []),
  );

  test('a rule whose class the Core does not name is just «القانون»', () {
    expect(ruleFor(const [], cohortName: '').titleIn(t), 'القانون');
  });

  for (final (audiences, words) in [
    (const [GroupAudience.members], 'المخدومين'),
    (const [GroupAudience.servants], 'الخدام'),
    (
      const [GroupAudience.members, GroupAudience.servants],
      'المخدومين والخدام',
    ),
    (const <GroupAudience>[], null),
  ]) {
    test('a rule for $audiences reaches «$words»', () {
      expect(ruleFor(audiences).audiences.inWords, words);
    });
  }

  for (final (count, items, questions) in [
    (0, null, null),
    (1, 'بند واحد', 'سؤال واحد'),
    (2, 'بندين', 'سؤالين'),
    (3, '٣ بنود', '٣ أسئلة'),
    (10, '١٠ بنود', '١٠ أسئلة'),
    (11, '١١ بند', '١١ سؤال'),
    (99, '٩٩ بند', '٩٩ سؤال'),
    (100, '١٠٠ بند', '١٠٠ سؤال'),
    (103, '١٠٣ بنود', '١٠٣ أسئلة'),
  ]) {
    GroupRuleVersion versionOf(List<String> keys) => GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(
          weekday: 0,
          items: [
            for (final key in keys)
              RuleItem(
                key: key,
                type: CoreItemType.check,
                target: 1,
                core: false,
              ),
          ],
        ),
      ],
    );

    test('$count items are counted as «$items»', () {
      final keys = [for (int i = 0; i < count; i++) 'c_$i'];

      expect(versionOf(keys).countsIn(t), items);
    });

    test('$count questions are counted as «$questions»', () {
      final keys = [for (int i = 0; i < count; i++) 'q_$i'];

      expect(versionOf(keys).countsIn(t), questions);
    });
  }

  test('an item on several days is counted once', () {
    const terce = RuleItem(
      key: 'prayer_terce',
      type: CoreItemType.check,
      target: 1,
      core: false,
    );
    const version = GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(weekday: 0, items: [terce]),
        RuleWeekday(weekday: 3, items: [terce]),
      ],
    );

    expect(version.countsIn(t), 'بند واحد');
  });

  test('items and questions are counted apart, parted by a comma', () {
    const version = GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(
          weekday: 0,
          items: [
            RuleItem(
              key: 'prayer_terce',
              type: CoreItemType.check,
              target: 1,
              core: false,
            ),
            RuleItem(
              key: 'q_00000001',
              type: CoreItemType.check,
              target: 1,
              core: false,
            ),
          ],
        ),
      ],
    );

    expect(version.countsIn(t), 'بند واحد، سؤال واحد');
  });
}
