import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

void main() {
  const profile = ServantNotebookCubitFixture.profile;
  const effectiveDate = '2026-11-21';
  const upcomingDate = '2026-12-14';
  const rule = RuleView(
    source: RuleSource.program,
    setByKind: 'program',
    effectiveDate: effectiveDate,
    weekdays: [],
    offeredItems: [],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'servant',
      effectiveDate: upcomingDate,
      weekdays: [],
      offeredItems: [],
    ),
  );

  late MockCoreNotebookApi notebookApi;

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    when(() => notebookApi.getRule(profile.id)).thenAnswer((_) async => rule);
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  Future<void> pumpScreen(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      ServantOwnRuleScreen(
        profileId: profile.id,
        displayName: profile.displayName,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('ServantOwnRuleScreen', () {
    testWidgets('his rule says from which day it applies, left to right', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        tester.widget<Text>(find.byKey(ServantOwnRuleHeaderKeys.setBy)).data,
        endsWith('من يوم: ${effectiveDate.leftToRightDate}'),
      );
    });

    testWidgets('his next rule says from which day it starts, left to right', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(ServantOwnRuleHeaderKeys.upcomingBanner),
                matching: find.byType(Text),
              ),
            )
            .data,
        'قانون جديد يبدأ من ${upcomingDate.leftToRightDate}',
      );
    });

    group('an item a service rule adds', () {
      const priestSource = ItemSource(
        kind: RuleSource.cohort,
        cohortId: 'service-1',
        cohortName: 'ثانوي',
        ruleId: 'rule-1',
        setByName: 'أبونا يوحنا',
      );
      const reading = RuleItem(
        key: 'r_0000abcd',
        type: CoreItemType.count,
        target: 2,
        core: false,
        reading: ReadingSpec(
          book: 'ACT',
          bookName: 'أعمال الرسل',
          fromChapter: 1,
          toChapter: 28,
        ),
        source: priestSource,
      );
      // The service's rule is his whole rule.
      const withReading = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        fullRuleSource: priestSource,
        offeredItems: [],
        weekdays: [
          RuleWeekday(weekday: 0, items: [reading]),
        ],
      );

      setUp(() {
        when(
          () => notebookApi.getRule(profile.id),
        ).thenAnswer((_) async => withReading);
      });

      testWidgets('is called by its book', (tester) async {
        await pumpScreen(tester);

        expect(
          tester
              .widget<Text>(
                find.byKey(ServantRuleItemRowKeys.nameFor(reading.key)),
              )
              .data,
          reading.name,
        );
      });

      testWidgets('his rule says the service rule is his whole rule', (
        tester,
      ) async {
        await pumpScreen(tester);

        expect(
          tester.widget<Text>(find.byKey(ServantOwnRuleHeaderKeys.source)).data,
          priestSource.origin(),
        );
      });

      testWidgets('says where it comes from and who set it', (tester) async {
        await pumpScreen(tester);

        expect(
          tester
              .widget<Text>(
                find.byKey(ServantRuleItemRowKeys.sourceFor(reading.key)),
              )
              .data,
          priestSource.inWords(),
        );
      });
    });
  });
}
