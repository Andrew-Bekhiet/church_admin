import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_tags.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/latin_digits.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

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

  GroupRule ruleWith({
    GroupRuleVersion? next,
    String cohortName = 'ثالثة ثانوي بنين',
    List<GroupAudience> audiences = const [GroupAudience.members],
    List<RuleWeekday>? weekdays,
  }) => GroupRule(
    id: ruleId,
    cohortId: 'cohort-1',
    cohortName: cohortName,
    audiences: audiences,
    mode: GroupRuleMode.add,
    startsOn: today.effectiveDate,
    canEdit: true,
    setByName: 'مينا فوزي',
    reaches: 4,
    current: weekdays == null
        ? today
        : GroupRuleVersion(
            effectiveDate: today.effectiveDate,
            weekdays: weekdays,
          ),
    next: next,
  );

  GroupRuleVersion nextOfMode(GroupRuleMode mode) =>
      GroupRuleVersion(effectiveDate: nextDay, mode: mode, weekdays: const []);

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  Finder tagWords(Key tag) => find.descendant(
    of: find.byKey(tag),
    matching: find.byKey(SpiritualNotebookTagKeys.label),
  );

  testWidgets('a rule that turns whole on a later day says from when', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(next: nextOfMode(GroupRuleMode.replace))),
    );

    expect(
      textOf(tester, GroupRuleCardKeys.nextFor(ruleId)),
      'من ${nextDay.leftToRightDate}: قانون كامل',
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

  testWidgets('a card is titled by its class, as a rule has no name', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith()),
    );

    expect(
      textOf(tester, GroupRuleCardKeys.titleFor(ruleId)),
      'قانون ثالثة ثانوي بنين',
    );
  });

  testWidgets('a card says whom the rule reaches', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith()),
    );

    expect(
      tester.widget<Text>(tagWords(GroupRuleTagsKeys.audienceFor(ruleId))).data,
      'المخدومين',
    );
  });

  testWidgets('a card counts its items instead of naming them', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith()),
    );

    expect(textOf(tester, GroupRuleCardKeys.countsFor(ruleId)), 'بندين');
  });

  testWidgets('a rule with no item shows no count', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(weekdays: const [])),
    );

    expect(find.byKey(GroupRuleCardKeys.countsFor(ruleId)), findsNothing);
  });

  testWidgets('a rule for nobody this app knows shows no tag of whom', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(audiences: const [])),
    );

    expect(find.byKey(GroupRuleTagsKeys.audienceFor(ruleId)), findsNothing);
  });

  testWidgets('a screen reader hears the title, the kind, whom it reaches, '
      'then the dates', (tester) async {
    final semantics = tester.ensureSemantics();
    final rule = ruleWith();
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: rule, onEnd: () {}),
    );

    final heard = tester
        .getSemantics(find.byKey(GroupRuleCardKeys.selfFor(ruleId)))
        .label;
    final places = [
      for (final words in [
        'قانون ثالثة ثانوي بنين',
        'بنود زيادة',
        'المخدومين',
        rule.datesIn(t),
      ])
        heard.indexOf(words),
    ];

    expect(places.first, 0);
    expect(places, orderedEquals(places.sorted((a, b) => a.compareTo(b))));
    semantics.dispose();
  });

  testWidgets('a card that opens says so to a screen reader and to the eye', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(), onOpen: () {}),
    );

    expect(
      tester.getSemantics(find.byKey(GroupRuleCardKeys.selfFor(ruleId))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(find.byKey(GroupRuleCardKeys.openFor(ruleId)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a card that does not open offers no tap', (tester) async {
    final semantics = tester.ensureSemantics();
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith()),
    );

    expect(
      tester.getSemantics(find.byKey(GroupRuleCardKeys.selfFor(ruleId))),
      isSemantics(isButton: false, hasTapAction: false),
    );
    expect(find.byKey(GroupRuleCardKeys.openFor(ruleId)), findsNothing);
    semantics.dispose();
  });

  testWidgets('the menu of a card is large enough to tap', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(), onEnd: () {}),
    );

    final target = tester.getSize(
      find.byKey(GroupRuleCardKeys.menuFor(ruleId)),
    );

    expect(target.width, greaterThanOrEqualTo(48));
    expect(target.height, greaterThanOrEqualTo(48));
  });

  testWidgets('a long class name and its tags wrap on a narrow phone with '
      'large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 2000)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: GroupRuleCard(
          rule: ruleWith(cohortName: 'إعدادي وثانوي بنين وبنات مار مرقس'),
          inheritedInWords: 'من خدمة إعدادي وثانوي بنين وبنات مار مرقس',
          onEnd: () {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final card = tester.getRect(
      find.byKey(GroupRuleCardKeys.selfFor(ruleId)),
    );
    for (final part in [
      GroupRuleCardKeys.titleFor(ruleId),
      GroupRuleTagsKeys.inheritedFor(ruleId),
      GroupRuleCardKeys.datesFor(ruleId),
    ]) {
      final rect = tester.getRect(find.byKey(part));
      expect(rect.left, greaterThanOrEqualTo(card.left), reason: '$part');
      expect(rect.right, lessThanOrEqualTo(card.right), reason: '$part');
    }
  });

  testWidgets("a service's rule is shown locked on a class", (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleCard(rule: ruleWith(), inheritedInWords: 'من خدمة ثانوي'),
    );

    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(GroupRuleTagsKeys.inheritedFor(ruleId)),
              matching: find.byType(Icon),
            ),
          )
          .icon,
      Symbols.lock,
    );
  });

  for (final dark in [false, true]) {
    testWidgets('every line reads on the card (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      final rule = ruleWith(next: nextOfMode(GroupRuleMode.replace));
      await SpiritualNotebookTestApp.pump(
        tester,
        GroupRuleCard(rule: rule, inheritedInWords: 'من خدمة ثانوي'),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      for (final text in [
        find.byKey(GroupRuleCardKeys.titleFor(ruleId)),
        tagWords(GroupRuleTagsKeys.modeFor(ruleId)),
        tagWords(GroupRuleTagsKeys.audienceFor(ruleId)),
        tagWords(GroupRuleTagsKeys.inheritedFor(ruleId)),
        find.byKey(GroupRuleCardKeys.datesFor(ruleId)),
        find.byKey(GroupRuleCardKeys.nextFor(ruleId)),
        find.byKey(GroupRuleCardKeys.setByFor(ruleId)),
        find.byKey(GroupRuleCardKeys.countsFor(ruleId)),
      ]) {
        final surface = find.ancestor(
          of: text,
          matching: find.byKey(SpiritualNotebookTagKeys.self),
        );
        final background = surface.evaluate().isEmpty
            ? NotebookContrast.surfaceUnder(tester, text)
            : (tester.widget<DecoratedBox>(surface).decoration
                      as ShapeDecoration)
                  .color;
        expect(
          NotebookContrast.textColorOf(
            tester,
            text,
          ).contrastAgainst(background ?? Colors.transparent),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$text',
        );
      }
    });
  }
}
