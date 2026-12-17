import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/latin_digits.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

/// One class rule in «قانون <الفصل>»: the version that takes over on a later
/// day, and its items in one line.
void main() {
  const ruleId = 'rule-1';
  const nextDay = '2026-12-11';
  const prayer = RuleItem(
    key: 'c_c7e73ebc',
    type: CoreItemType.count,
    target: 3,
    core: false,
    title: 'صلاة قبل الأكل',
  );
  const acts = RuleItem(
    key: 'r_2090b2ca',
    type: CoreItemType.count,
    target: 2,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
    ),
  );
  const today = GroupRuleVersion(
    effectiveDate: '2026-12-10',
    mode: GroupRuleMode.add,
    weekdays: [
      RuleWeekday(weekday: 4, items: [prayer, acts]),
    ],
  );

  GroupRule ruleWith({GroupRuleVersion? next}) => GroupRule(
    id: ruleId,
    cohortId: 'cohort-1',
    cohortName: 'ثالثة ثانوي بنين',
    audiences: const [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: today.effectiveDate,
    canEdit: true,
    setByName: 'مينا فوزي',
    reaches: 4,
    current: today,
    next: next,
  );

  GroupRuleVersion nextOfMode(GroupRuleMode mode) =>
      GroupRuleVersion(effectiveDate: nextDay, mode: mode, weekdays: const []);

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  testWidgets('a rule that turns whole on a later day says from when', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(next: nextOfMode(GroupRuleMode.replace))),
    );

    expect(
      textOf(tester, GroupRuleCardKeys.nextFor(ruleId)),
      'من ${nextDay.leftToRightDate}: ${GroupRuleMode.replace.label}',
    );
  });

  testWidgets('a rule that keeps its kind on a later day says new items come '
      'then', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(next: nextOfMode(GroupRuleMode.add))),
    );

    expect(
      textOf(tester, GroupRuleCardKeys.nextFor(ruleId)),
      'من ${nextDay.leftToRightDate}: بنود جديدة',
    );
  });

  testWidgets('the coming change writes its day in Arabic-Indic digits', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(next: nextOfMode(GroupRuleMode.replace))),
    );

    expect(
      LatinDigits.textsUnder(
        tester,
        find.byKey(GroupRuleCardKeys.nextFor(ruleId)),
      ),
      isEmpty,
    );
  });

  testWidgets('a rule with no later version shows no coming change', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith()),
    );

    expect(find.byKey(GroupRuleCardKeys.nextFor(ruleId)), findsNothing);
  });

  testWidgets('a reading reads as one item among the others', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith()),
    );

    expect(
      textOf(tester, GroupRuleCardKeys.itemsFor(ruleId)),
      'صلاة قبل الأكل، أعمال الرسل (إصحاحين في اليوم)',
    );
  });

  for (final dark in [false, true]) {
    testWidgets('every line reads on the card (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      final rule = ruleWith(next: nextOfMode(GroupRuleMode.replace));
      await SpiritualNotebookTestApp.pump(
        tester,
        GroupRuleCard(rule: rule, inheritedFrom: 'خدمة ثانوي'),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      for (final line in [
        GroupRuleCardKeys.modeFor(ruleId),
        GroupRuleCardKeys.datesFor(ruleId),
        GroupRuleCardKeys.nextFor(ruleId),
        GroupRuleCardKeys.setByFor(ruleId),
        GroupRuleCardKeys.itemsFor(ruleId),
        GroupRuleCardKeys.inheritedFor(ruleId),
      ]) {
        final text = find.byKey(line);
        expect(
          NotebookContrast.textColorOf(
            tester,
            text,
          ).contrastAgainst(NotebookContrast.surfaceUnder(tester, text)),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$line',
        );
      }
    });
  }
}
