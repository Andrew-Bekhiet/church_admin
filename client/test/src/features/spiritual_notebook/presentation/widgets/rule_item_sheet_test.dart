import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const open = Key('open');

  Future<List<RuleItemEdit?>> openSheet(
    WidgetTester tester,
    RuleEntry entry, {
    Size size = const Size(400, 900),
  }) async {
    final results = <RuleItemEdit?>[];
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: open,
          onPressed: () async =>
              results.add(await RuleItemSheet.show(context, entry: entry)),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.byKey(open));
    await tester.pumpAndSettle();

    return results;
  }

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  group('RuleItemSheet', () {
    testWidgets('days changed alone leave the targets as they were', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(
          GroupedRuleItem({0: jesusPrayer, 5: jesusPrayer.copyWith(target: 9)}),
        ),
      );

      await tap(tester, WeekdayChipsKeys.dayFor(1));
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItemDays({0, 1, 5}),
      ]);
    });

    testWidgets('a day tapped again is taken off', (tester) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(
          const GroupedRuleItem({0: jesusPrayer, 1: jesusPrayer}),
        ),
      );

      await tap(tester, WeekdayChipsKeys.dayFor(1));
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItemDays({0}),
      ]);
    });

    for (final (name, key, days) in [
      ('every day', WeekdayChipsKeys.everyDay, {0, 1, 2, 3, 4, 5, 6}),
      ('the work week', WeekdayChipsKeys.workWeek, {0, 1, 2, 3, 4}),
      ('the weekend', WeekdayChipsKeys.weekend, {5, 6}),
    ]) {
      testWidgets('the shortcut for $name picks its days', (tester) async {
        final results = await openSheet(
          tester,
          HeldRuleEntry(const GroupedRuleItem({2: jesusPrayer})),
        );

        await tap(tester, key);
        await tap(tester, RuleItemSheetKeys.done);

        expect(results, [SetRuleItemDays(days)]);
      });
    }

    testWidgets('a target typed in Arabic digits is the new target', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: jesusPrayer})),
      );

      await tester.enterText(find.byKey(RuleItemSheetKeys.target), '١٠٠');
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItemDays({0}, target: 100),
      ]);
    });

    testWidgets('the plus button adds one to the target', (tester) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: jesusPrayer})),
      );

      await tap(tester, RuleItemSheetKeys.increment);
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItemDays({0}, target: 51),
      ]);
    });

    testWidgets('the minus button takes one from the target', (tester) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: jesusPrayer})),
      );

      await tap(tester, RuleItemSheetKeys.decrement);
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItemDays({0}, target: 49),
      ]);
    });

    testWidgets('a target out of range keeps it open and says why', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: jesusPrayer})),
      );

      await tester.enterText(find.byKey(RuleItemSheetKeys.target), '0');
      await tap(tester, RuleItemSheetKeys.done);

      expect(
        tester
            .widget<AdvancedTextInput<RuleItemError>>(
              find.byKey(RuleItemSheetKeys.target),
            )
            .field
            .error,
        RuleItemError.targetOutOfRange,
      );
      expect(results, isEmpty);
    });

    testWidgets('with no day picked it stays open and says why', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: jesusPrayer})),
      );

      await tap(tester, WeekdayChipsKeys.dayFor(0));
      await tap(tester, RuleItemSheetKeys.done);

      expect(find.byKey(WeekdayChipsKeys.error), findsOneWidget);
      expect(results, isEmpty);
    });

    testWidgets('an item not in the rule opens on every day', (tester) async {
      final results = await openSheet(tester, const OfferedRuleEntry(prime));

      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [SetRuleItemDays(WeekdaySet.everyDay.days)]);
    });

    testWidgets('an item not in the rule has nothing to remove', (
      tester,
    ) async {
      await openSheet(tester, const OfferedRuleEntry(prime));

      expect(find.byKey(RuleItemSheetKeys.remove), findsNothing);
    });

    testWidgets('the remove button removes it', (tester) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: prime})),
      );

      await tap(tester, RuleItemSheetKeys.remove);

      expect(results, [const RemoveRuleItem()]);
    });

    for (final (name, key) in [
      ('done', RuleItemSheetKeys.done),
      ('remove', RuleItemSheetKeys.remove),
    ]) {
      testWidgets('a second tap on $name leaves the screen behind it', (
        tester,
      ) async {
        final results = await openSheet(
          tester,
          HeldRuleEntry(const GroupedRuleItem({0: prime})),
        );

        final press = tester
            .widget<ButtonStyleButton>(find.byKey(key))
            .onPressed;
        press?.call();
        press?.call();
        await tester.pumpAndSettle();

        expect(results, hasLength(1));
        expect(find.byKey(open), findsOneWidget);
      });
    }

    testWidgets('an item done or not has no target', (tester) async {
      await openSheet(tester, const OfferedRuleEntry(prime));

      expect(find.byKey(RuleItemSheetKeys.target), findsNothing);
    });

    testWidgets('a narrow phone with large text and a keyboard reaches every '
        'control', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      final results = await openSheet(
        tester,
        HeldRuleEntry(const GroupedRuleItem({0: jesusPrayer})),
        size: const Size(320, 640),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(tester, RuleItemSheetKeys.remove);

      expect(results, [const RemoveRuleItem()]);
    });
  });
}
