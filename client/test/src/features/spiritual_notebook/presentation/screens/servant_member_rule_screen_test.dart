import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_locked_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';

/// A member's rule as shown: the days it starts from read left to right in a
/// right-to-left line, where each item comes from, and his editor.
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const memberName = 'ماركو مينا';
  const today = CairoDay(year: 2026, month: 12, day: 1);
  const effectiveDate = '2026-11-21';
  const upcomingDate = '2026-12-14';
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    effectiveDate: effectiveDate,
    weekdays: [],
    offeredItems: [],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'account',
      effectiveDate: upcomingDate,
      weekdays: [],
      offeredItems: [],
    ),
  );

  const classSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'cohort-1',
    cohortName: 'رابعة',
    ruleId: 'rule-1',
    setByName: 'بيشوي سمير',
  );
  const ownPrayer = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
    source: ItemSource(kind: RuleSource.personal),
  );
  const classReading = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 1,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
    ),
    source: classSource,
  );
  // His own rule with a reading his class adds on top.
  const mixedRule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    effectiveDate: effectiveDate,
    fullRuleSource: ItemSource(kind: RuleSource.personal),
    offeredItems: [ownPrayer],
    weekdays: [
      RuleWeekday(weekday: 0, items: [ownPrayer, classReading]),
    ],
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  tearDown(defaultTearDown);

  group('ServantMemberRuleView', () {
    testWidgets('the rule says from which day it applies, left to right', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: rule,
            canSetRule: false,
          ),
          displayName: memberName,
        ),
      );

      expect(
        textOf(tester, ServantRuleHeaderKeys.setBy),
        'من يوم: ${effectiveDate.leftToRightDate}',
      );
    });

    testWidgets('the next rule says from which day it starts, left to right', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: rule,
            canSetRule: false,
          ),
          displayName: memberName,
        ),
      );

      expect(
        textOf(tester, ServantRuleHeaderKeys.upcomingStart),
        'قانون جديد يبدأ من ${upcomingDate.leftToRightDate}',
      );
    });
  });

  group('ServantMemberRuleView sources', () {
    testWidgets('an item his class adds says a class rule put it there', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: mixedRule,
            canSetRule: false,
          ),
          displayName: memberName,
          knownCohorts: [classCohort],
        ),
      );

      expect(
        tester
            .widget<RuleTag>(
              find.byKey(RuleEntryTileKeys.tagFor(classReading.key)),
            )
            .label,
        'من قانون الفصل',
      );
    });

    testWidgets('an item of his own rule names no source of its own', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: mixedRule,
            canSetRule: false,
          ),
          displayName: memberName,
          knownCohorts: [classCohort],
        ),
      );

      expect(
        find.byKey(RuleEntryTileKeys.tileFor(ownPrayer.key)),
        findsOneWidget,
      );
      expect(
        find.byKey(RuleEntryTileKeys.tagFor(ownPrayer.key)),
        findsNothing,
      );
    });

    testWidgets('beside the editor, what his class adds shows apart with '
        'where it comes from', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: mixedRule,
            canSetRule: true,
          ),
          displayName: memberName,
          knownCohorts: [classCohort],
        ),
      );

      expect(
        tester
            .widget<RuleLockedItems>(
              find.byKey(ServantMemberRuleScreenKeys.groupItems),
            )
            .title,
        'من قانون الفصل',
      );
      expect(
        find.byKey(RuleLockedItemsKeys.itemFor(classReading.key)),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.byKey(RuleLockedItemsKeys.whyLocked)).data,
        'بتتغير من قانون الفصل أو الخدمة، مش من هنا.',
      );
    });

    testWidgets('the rule says where his full rule comes from', (
      tester,
    ) async {
      const classRule = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        fullRuleSource: classSource,
        offeredItems: [],
        weekdays: [],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: classRule,
            canSetRule: false,
          ),
          displayName: memberName,
          knownCohorts: [classCohort],
        ),
      );

      expect(
        tester
            .widget<RuleTag>(find.byKey(ServantRuleHeaderKeys.sourceTag))
            .label,
        classSource.originIn(t, known: const [classCohort]),
      );
    });
  });

  group('ServantMemberRuleView editor', () {
    Future<void> pumpView(WidgetTester tester, RuleView rule) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberRuleView(
          state: ServantMemberRuleLoaded(
            today: today,
            rule: rule,
            canSetRule: true,
          ),
          displayName: memberName,
          knownCohorts: const [classCohort],
        ),
      );
    }

    const classRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      fullRuleSource: classSource,
      offeredItems: [ownPrayer],
      weekdays: [
        RuleWeekday(weekday: 0, items: [classReading]),
      ],
    );
    const programRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      fullRuleSource: ItemSource(kind: RuleSource.program),
      offeredItems: [ownPrayer],
      weekdays: [
        RuleWeekday(weekday: 0, items: [ownPrayer]),
      ],
    );

    testWidgets("with his class's full rule, his editor starts from the "
        "program's items", (tester) async {
      await pumpView(tester, classRule);

      expect(
        find.byKey(RuleEntryTileKeys.daysFor(ownPrayer.key)),
        findsOneWidget,
      );
      expect(
        find.byKey(RuleEntryTileKeys.tileFor(classReading.key)),
        findsNothing,
      );
    });

    testWidgets("with his class's full rule, the editor says his own rule "
        'would take over', (tester) async {
      await pumpView(tester, classRule);

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.ownRuleTakesOver),
        classRule.ownRuleTakesOverIn(t, known: const [classCohort]),
      );
    });

    testWidgets("with the default rule, his editor starts from the program's "
        'items', (tester) async {
      await pumpView(tester, programRule);

      expect(
        find.byKey(RuleEntryTileKeys.daysFor(ownPrayer.key)),
        findsOneWidget,
      );
      expect(
        find.byKey(RuleEntryTileKeys.tileFor(classReading.key)),
        findsNothing,
      );
    });

    testWidgets('with the default rule, the editor warns of nothing', (
      tester,
    ) async {
      await pumpView(tester, programRule);

      expect(
        find.byKey(ServantMemberRuleScreenKeys.ownRuleTakesOver),
        findsNothing,
      );
    });
  });
}
