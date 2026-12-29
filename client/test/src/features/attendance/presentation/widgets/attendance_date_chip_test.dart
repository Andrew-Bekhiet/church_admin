import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_date_chip.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/calendar_day_with_indicator_widget.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';

void main() {
  group('AttendanceDateChip', () {
    final realTestTime = DateTime(2026, 12, 7);
    final testDate = DateUtils.dateOnly(
      realTestTime.copyWith(
        day: DateUtils.getDaysInMonth(realTestTime.year, realTestTime.month),
      ),
    );
    final recordedDates = [
      testDate.copyWith(day: 10),
      testDate.copyWith(day: 20),
    ];

    Widget buildSubject({
      required DateTime date,
      required ValueChanged<DateTime> onDateSelected,
      Set<DateTime> recordedDays = const {},
      Color? indicatorColor,
    }) {
      return TranslationProvider(
        child: MaterialApp(
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          locale: const Locale('ar'),
          home: Scaffold(
            body: Center(
              child: AttendanceDateChip(
                clock: Clock.fixed(testDate),
                date: date,
                onDateSelected: onDateSelected,
                recordedDays: recordedDays,
                indicatorColor: indicatorColor,
              ),
            ),
          ),
        ),
      );
    }

    final datePicker = find.byType(CalendarDatePicker2WithActionButtons);

    Finder selectableDays() => find.descendant(
      of: datePicker,
      matching: find.byType(InkResponse),
    );

    testWidgets('day cell indicators match only recorded days', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          date: testDate,
          recordedDays: recordedDates.toSet(),
          onDateSelected: (_) {},
        ),
      );

      await tester.tap(find.byType(AttendanceDateChip));
      await tester.pumpAndSettle();

      expect(
        find.byType(CalendarDayWithIndicatorWidget),
        findsNWidgets(recordedDates.length),
      );
      expect(
        tester
            .widgetList<CalendarDayWithIndicatorWidget>(
              find.byType(CalendarDayWithIndicatorWidget),
            )
            .map((c) => DateUtils.dateOnly(c.date)),
        orderedEquals(recordedDates),
      );

      expect(tester.textIn(selectableDays().last), '${testDate.day}');
    });

    testWidgets('allows selecting any day without records', (tester) async {
      DateTime? selected;
      await tester.pumpWidget(
        buildSubject(
          date: testDate,
          recordedDays: recordedDates.toSet(),
          onDateSelected: (date) => selected = date,
        ),
      );

      await tester.tap(find.byType(AttendanceDateChip));
      await tester.pumpAndSettle();

      final fifteenth = selectableDays().at(14);
      expect(tester.textIn(fifteenth), '15');

      await tester.tap(fifteenth);
      await tester.pumpAndSettle();

      final okButton = find
          .descendant(of: datePicker, matching: find.byType(InkWell))
          .last;
      expect(
        tester.textIn(okButton),
        MaterialLocalizations.of(
          tester.element(datePicker),
        ).okButtonLabel.toUpperCase(),
      );
      await tester.tap(okButton);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(DateUtils.dateOnly(selected!), testDate.copyWith(day: 15));
    });
  });
}
