import 'dart:ui';

import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_target_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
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
  const open = ValueKey(#open);

  Future<List<RuleItemEdit?>> openSheet(
    WidgetTester tester,
    RuleEntry entry, {
    Size size = const Size(400, 900),
    ThemeData? theme,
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
      theme: theme,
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
    testWidgets('its days and its target come back as one change', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
      );

      await tap(tester, WeekdayChipsKeys.dayFor(CoreWeekday.monday));
      await tap(tester, RuleItemTargetFieldKeys.increment);
      await tap(tester, RuleItemTargetFieldKeys.increment);
      await tap(tester, RuleItemTargetFieldKeys.decrement);
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItem(jesusPrayer, {
          CoreWeekday.sunday,
          CoreWeekday.monday,
        }, target: 51),
      ]);
    });

    testWidgets('a shortcut picks its days', (tester) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.tuesday: jesusPrayer})),
      );

      await tap(tester, WeekdayChipsKeys.setFor(WeekdaySet.weekend));
      await tap(tester, RuleItemSheetKeys.done);

      expect(results, [
        const SetRuleItem(jesusPrayer, {
          CoreWeekday.friday,
          CoreWeekday.saturday,
        }),
      ]);
    });

    testWidgets('with no day picked it stays open and says why', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
      );

      await tap(tester, WeekdayChipsKeys.dayFor(CoreWeekday.sunday));
      await tap(tester, RuleItemSheetKeys.done);

      expect(find.byKey(WeekdayChipsKeys.error), findsOneWidget);
      expect(results, isEmpty);
    });

    testWidgets('a screen reader hears that a day is missing', (tester) async {
      final semantics = tester.ensureSemantics();
      await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
      );

      await tap(tester, WeekdayChipsKeys.dayFor(CoreWeekday.sunday));
      await tap(tester, RuleItemSheetKeys.done);

      expect(
        tester.getSemantics(find.byKey(WeekdayChipsKeys.error)),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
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
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: prime})),
      );

      await tap(tester, RuleItemSheetKeys.remove);

      expect(results, [const RemoveRuleItem(prime)]);
    });

    for (final (name, key) in [
      ('done', RuleItemSheetKeys.done),
      ('remove', RuleItemSheetKeys.remove),
    ]) {
      testWidgets('a second activation of $name leaves the screen behind it', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final results = await openSheet(
          tester,
          HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: prime})),
        );

        await tester.ensureVisible(find.byKey(key));
        await tester.pumpAndSettle();
        final node = tester.getSemantics(find.byKey(key)).id;
        for (int activation = 0; activation < 2; activation++) {
          tester.binding.renderViews.first.owner?.semanticsOwner?.performAction(
            node,
            SemanticsAction.tap,
          );
        }
        await tester.pumpAndSettle();

        expect(results, hasLength(1));
        expect(find.byKey(open), findsOneWidget);
        semantics.dispose();
      });
    }

    testWidgets('an item done or not has no target', (tester) async {
      await openSheet(tester, const OfferedRuleEntry(prime));

      expect(find.byKey(RuleItemTargetFieldKeys.target), findsNothing);
    });

    testWidgets('a target that differs by day says each with its days', (
      tester,
    ) async {
      await openSheet(
        tester,
        HeldRuleEntry(
          RuleItemByDay({
            CoreWeekday.sunday: jesusPrayer,
            CoreWeekday.monday: jesusPrayer,
            CoreWeekday.friday: jesusPrayer.copyWith(target: 9),
          }),
        ),
      );

      expect(find.byKey(RuleItemTargetFieldKeys.differsByDay), findsOneWidget);
      expect(
        [
          for (final index in [0, 1])
            tester
                .widget<Text>(
                  find.byKey(RuleItemTargetFieldKeys.targetOfDaysFor(index)),
                )
                .data,
        ],
        ['٥٠: أحد، اتنين', '٩: جمعة'],
      );
    });

    testWidgets('a target that is one number says nothing of days', (
      tester,
    ) async {
      await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
      );

      expect(find.byKey(RuleItemTargetFieldKeys.differsByDay), findsNothing);
    });

    for (final (name, item, title) in [
      ('a counted item', jesusPrayer, 'الهدف اليومي'),
      (
        'a reading',
        const RuleItem(
          key: 'r_00000001',
          type: CoreItemType.count,
          target: 2,
          core: false,
          reading: ReadingSpec(book: 'ACT', fromChapter: 1, toChapter: 28),
        ),
        'إصحاحات في اليوم',
      ),
    ]) {
      testWidgets('the target of $name is called by what it counts', (
        tester,
      ) async {
        await openSheet(tester, OfferedRuleEntry(item));

        expect(
          tester
              .widget<AdvancedTextInput<RuleItemError>>(
                find.byKey(RuleItemTargetFieldKeys.target),
              )
              .labelText,
          title,
        );
      });
    }

    for (final dark in [false, true]) {
      testWidgets('the done button reads (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await openSheet(
          tester,
          const OfferedRuleEntry(prime),
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final label = find.descendant(
          of: find.byKey(RuleItemSheetKeys.done),
          matching: find.byType(Text),
        );
        expect(
          NotebookContrast.textColorOf(
            tester,
            label,
          ).contrastAgainst(NotebookContrast.surfaceUnder(tester, label)),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
        );
      });
    }

    const statusBar = 40.0;
    const dragHandle = 48.0;
    const smallPhone = Size(320, 640);
    const keyboard = 300.0;
    const topOfSheet = statusBar + dragHandle;
    final topOfKeyboard = smallPhone.height - keyboard;

    void useLargeTextOnASmallPhone(WidgetTester tester) {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view
        ..viewInsets = const FakeViewPadding(bottom: keyboard)
        ..padding = const FakeViewPadding(top: statusBar)
        ..viewPadding = const FakeViewPadding(top: statusBar);
    }

    testWidgets('a refusal for no day is brought into view', (tester) async {
      useLargeTextOnASmallPhone(tester);
      await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
        size: smallPhone,
      );

      await tap(tester, WeekdayChipsKeys.dayFor(CoreWeekday.sunday));
      await tap(tester, RuleItemSheetKeys.done);

      final error = tester.getRect(find.byKey(WeekdayChipsKeys.error));
      expect(error.top, greaterThanOrEqualTo(topOfSheet));
      expect(error.bottom, lessThanOrEqualTo(topOfKeyboard));
    });

    testWidgets('a refusal of the target is brought into view', (
      tester,
    ) async {
      useLargeTextOnASmallPhone(tester);
      await openSheet(
        tester,
        HeldRuleEntry(
          RuleItemByDay({
            CoreWeekday.sunday: jesusPrayer,
            CoreWeekday.friday: jesusPrayer.copyWith(target: 9),
          }),
        ),
        size: smallPhone,
      );
      await tester.enterText(find.byKey(RuleItemTargetFieldKeys.target), '0');
      await tester.pumpAndSettle();

      await tap(tester, RuleItemSheetKeys.done);

      final field = tester.getRect(find.byKey(RuleItemTargetFieldKeys.target));
      expect(field.top, greaterThanOrEqualTo(topOfSheet));
      expect(field.bottom, lessThanOrEqualTo(topOfKeyboard));
    });

    testWidgets('the remove button ends above the navigation bar', (
      tester,
    ) async {
      const navigationBar = 48.0;
      const phone = Size(400, 900);
      tester.view
        ..padding = const FakeViewPadding(bottom: navigationBar)
        ..viewPadding = const FakeViewPadding(bottom: navigationBar);
      await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: prime})),
      );

      expect(
        tester.getRect(find.byKey(RuleItemSheetKeys.remove)).bottom,
        lessThanOrEqualTo(phone.height - navigationBar),
      );
    });

    testWidgets('the sheet keeps between the status bar and the keyboard', (
      tester,
    ) async {
      useLargeTextOnASmallPhone(tester);
      await openSheet(
        tester,
        HeldRuleEntry(const RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
        size: smallPhone,
      );

      await tester.ensureVisible(find.byKey(RuleItemSheetKeys.remove));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byKey(RuleItemSheetKeys.self)).top,
        greaterThanOrEqualTo(topOfSheet),
      );
      expect(
        tester.getRect(find.byKey(RuleItemSheetKeys.remove)).bottom,
        lessThanOrEqualTo(topOfKeyboard),
      );
    });

    testWidgets('a narrow phone with large text and a keyboard reaches every '
        'control', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      final results = await openSheet(
        tester,
        HeldRuleEntry(
          RuleItemByDay({
            CoreWeekday.sunday: jesusPrayer,
            CoreWeekday.monday: jesusPrayer,
            CoreWeekday.friday: jesusPrayer.copyWith(target: 9),
          }),
        ),
        size: smallPhone,
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(tester, RuleItemSheetKeys.remove);

      expect(results, [const RemoveRuleItem(jesusPrayer)]);
    });
  });
}
