import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';

/// A member's rule reads like «قانوني»: the same header, the same weekday
/// cards, and what his class adds in the same rows.
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const memberName = 'ماركو مينا';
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
        state: ServantMemberRuleLoaded(rule: rule, canSetRule: canSetRule),
        displayName: memberName,
        knownCohorts: const [classCohort],
      ),
    );
  }

  Finder weekdayCard(RuleWeekday weekday) =>
      find.byKey(ServantRuleReadOnlyViewKeys.weekdayFor(weekday.weekday));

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
                matching: find.byKey(ServantRuleHeaderKeys.name),
              ),
            )
            .data,
        memberName,
      );
    });
  });

  group('ServantMemberRuleView read only', () {
    testWidgets('each weekday of his rule shows as a card of «قانوني»', (
      tester,
    ) async {
      await pumpView(tester, canSetRule: false);

      expect(
        [
          for (final weekday in rule.weekdays)
            tester.widget(weekdayCard(weekday)),
        ],
        everyElement(isA<ServantRuleWeekdayCard>()),
      );
    });

    testWidgets('his rule shows one card per weekday', (tester) async {
      await pumpView(tester, canSetRule: false);

      expect(
        find.byType(ServantRuleWeekdayCard),
        findsNWidgets(rule.weekdays.length),
      );
    });

    testWidgets('an item his class adds shows in its weekday with where it '
        'comes from', (tester) async {
      await pumpView(tester, canSetRule: false);

      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: weekdayCard(saturday),
                matching: find.byKey(
                  ServantRuleItemRowKeys.sourceFor(classReading.key),
                ),
              ),
            )
            .data,
        classSource.inWords(known: const [classCohort]),
      );
    });

    testWidgets('what his class adds shows nowhere apart', (tester) async {
      await pumpView(tester, canSetRule: false);

      expect(find.byKey(ServantMemberRuleScreenKeys.groupItems), findsNothing);
    });
  });

  group('ServantMemberRuleView editor', () {
    testWidgets('what his class adds shows in the card a weekday has', (
      tester,
    ) async {
      await pumpView(tester, canSetRule: true);

      expect(
        tester.widget(find.byKey(ServantMemberRuleScreenKeys.groupItems)),
        isA<ServantRuleItemsCard>(),
      );
    });

    testWidgets('what his class adds shows in the rows a weekday has', (
      tester,
    ) async {
      await pumpView(tester, canSetRule: true);

      expect(
        [
          for (final row in tester.widgetList<ServantRuleItemRow>(
            find.descendant(
              of: find.byKey(ServantMemberRuleScreenKeys.groupItems),
              matching: find.byType(ServantRuleItemRow),
            ),
          ))
            row.item.key,
        ],
        [classReading.key],
      );
    });
  });

  testWidgets("a weekday of «قانوني» is drawn in the same card as his class's "
      'items', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      ServantRuleWeekdayCard(weekday: saturday),
    );

    expect(find.byType(ServantRuleItemsCard), findsOneWidget);
  });
}
