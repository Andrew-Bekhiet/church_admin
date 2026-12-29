import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 22);
  const tomorrow = CairoDay(year: 2026, month: 12, day: 23);
  const nextWeek = CairoDay(year: 2026, month: 12, day: 29);

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('RuleStartChips', () {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('the chosen day and the others read ($theme)', (
        tester,
      ) async {
        final appTheme = NotebookContrast.appTheme(dark: dark);
        await SpiritualNotebookTestApp.pump(
          tester,
          RuleStartChips(
            today: today,
            startsOn: today,
            onChosen: (_) {},
          ),
          theme: appTheme,
        );
        await tester.pumpAndSettle();

        for (final key in [
          RuleStartChipsKeys.today,
          RuleStartChipsKeys.tomorrow,
        ]) {
          final colors = NotebookContrast.chipColorsOf(
            tester,
            find.byKey(key),
          );

          expect(
            colors.label.contrastAgainst(colors.fill),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
        }
      });
    }

    testWidgets('a day picked from the calendar is written on its chip and '
        'shown as chosen', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleStartChips(
          today: today,
          startsOn: nextWeek,
          onChosen: (_) {},
        ),
      );

      final chip = tester.widget<NotebookChoiceChip>(
        find.byKey(RuleStartChipsKeys.otherDay),
      );

      expect((chip.isSelected, chip.label), (true, nextWeek.dayAndMonth));
    });

    testWidgets('a day of another year names its year', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleStartChips(
          today: today,
          startsOn: const CairoDay(year: 2027, month: 1, day: 3),
          onChosen: (_) {},
        ),
      );

      expect(
        tester
            .widget<NotebookChoiceChip>(
              find.byKey(RuleStartChipsKeys.otherDay),
            )
            .label,
        '٣ يناير ٢٠٢٧',
      );
    });

    for (final (name, key, day) in [
      ('today', RuleStartChipsKeys.today, today),
      ('tomorrow', RuleStartChipsKeys.tomorrow, tomorrow),
    ]) {
      testWidgets('the $name chip chooses $name', (tester) async {
        CairoDay? chosen;
        await SpiritualNotebookTestApp.pump(
          tester,
          RuleStartChips(
            today: today,
            startsOn: nextWeek,
            onChosen: (day) => chosen = day,
          ),
        );

        await tester.tapKey(key);

        expect(chosen, day);
      });
    }

    testWidgets('a day picked from the calendar is chosen', (tester) async {
      CairoDay? chosen;
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleStartChips(
          today: today,
          startsOn: nextWeek,
          onChosen: (day) => chosen = day,
        ),
      );
      await tester.tapKey(RuleStartChipsKeys.otherDay);

      Navigator.of(
        tester.element(find.byType(DatePickerDialog)),
      ).pop(DateTime(2027, 1, 5));
      await tester.pumpAndSettle();

      expect(chosen, const CairoDay(year: 2027, month: 1, day: 5));
    });

    testWidgets('a second activation of the date chip opens one calendar', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleStartChips(
          today: today,
          startsOn: today,
          onChosen: (_) {},
        ),
      );

      final choose = tester
          .widget<NotebookChoiceChip>(
            find.byKey(RuleStartChipsKeys.otherDay),
          )
          .onSelected;

      choose?.call(true);
      choose?.call(true);
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('a day before the earliest cannot be chosen', (tester) async {
      CairoDay? chosen;
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleStartChips(
          today: today,
          startsOn: nextWeek,
          earliest: tomorrow,
          onChosen: (day) => chosen = day,
        ),
      );

      await tester.tapKey(RuleStartChipsKeys.today);

      expect(chosen, isNull);
    });

    testWidgets('while a save is on its way no day can be chosen', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const RuleStartChips(
          today: today,
          startsOn: today,
          onChosen: null,
        ),
      );

      await tester.tapKey(RuleStartChipsKeys.otherDay);

      expect(find.byType(DatePickerDialog), findsNothing);
    });
  });
}
