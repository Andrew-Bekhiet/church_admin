import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_day_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_locked_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';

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
  final classSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: classCohort.id,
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
  final classReading = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 1,
    core: false,
    reading: const ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
    ),
    source: classSource,
  );
  final saturday = RuleWeekday(weekday: 0, items: [ownPrayer, classReading]);
  const tuesday = RuleWeekday(weekday: 3, items: [ownPrayer]);
  final rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    setByName: 'أبونا مينا',
    effectiveDate: '2026-11-21',
    fullRuleSource: const ItemSource(kind: RuleSource.personal),
    offeredItems: const [ownPrayer],
    weekdays: [saturday, tuesday],
  );

  Future<void> pumpView(WidgetTester tester, {required bool canSetRule}) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return SpiritualNotebookTestApp.pump(
      tester,
      ServantMemberRuleView(
        state: ServantMemberRuleLoaded(
          today: today,
          rule: rule,
          canSetRule: canSetRule,
        ),
        displayName: memberName,
        knownCohorts: const [classCohort],
      ),
    );
  }

  tearDown(defaultTearDown);

  group('ServantMemberRuleView header', () {
    testWidgets('his rule is headed as «قانوني» is', (tester) async {
      await pumpView(tester, canSetRule: false);

      expect(
        tester.widget(find.byKey(ServantMemberRuleScreenKeys.header)),
        isA<ServantRuleHeader>(),
      );
    });

    testWidgets('the header names him', (tester) async {
      await pumpView(tester, canSetRule: false);

      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(ServantMemberRuleScreenKeys.header),
                matching: find.byKey(ServantRuleHeaderKeys.heading),
              ),
            )
            .data,
        memberName,
      );
    });
  });

  group('ServantMemberRuleView read only', () {
    testWidgets('his rule shows grouped by item, as «قانوني» does', (
      tester,
    ) async {
      await pumpView(tester, canSetRule: false);

      expect(
        find.descendant(
          of: find.byKey(ServantMemberRuleScreenKeys.readOnlyRule),
          matching: find.byKey(RuleSectionsViewKeys.self),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an item his class adds shows in its weekday with where it '
        'comes from', (tester) async {
      await pumpView(tester, canSetRule: false);

      await tester.tap(find.byKey(RuleDayStripKeys.dayFor(CoreWeekday.sunday)));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<RuleTag>(
              find.byKey(RuleEntryTileKeys.tagFor(classReading.key)),
            )
            .label,
        'من قانون الفصل',
      );
    });

    testWidgets('what his class adds shows nowhere apart', (tester) async {
      await pumpView(tester, canSetRule: false);

      expect(find.byKey(ServantMemberRuleScreenKeys.groupItems), findsNothing);
    });
  });

  group('ServantMemberRuleView editor', () {
    testWidgets('what his class adds is listed apart, locked', (tester) async {
      await pumpView(tester, canSetRule: true);

      expect(
        [
          for (final entry
              in tester
                  .widget<RuleLockedItems>(
                    find.byKey(ServantMemberRuleScreenKeys.groupItems),
                  )
                  .entries)
            entry.item.key,
        ],
        [classReading.key],
      );
    });
  });
}
