import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/date_range_picker.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/calendar_dialog_tester.dart';

void main() {
  Future<DateTimeRange?> pick(
    WidgetTester tester, {
    required DateTimeRange initialRange,
    required List<int> days,
    required Future<void> Function() close,
  }) async {
    DateTimeRange? range;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                key: DateRangePickerHarnessKeys.open,
                onPressed: () async => range = await DateRangePicker.show(
                  context,
                  initialRange: initialRange,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2026, 12, 31),
                ),
                child: const SizedBox.square(dimension: 48),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(DateRangePickerHarnessKeys.open));
    await tester.pumpAndSettle();
    await tester.chooseDays(days);
    await close();

    return range;
  }

  final initialRange = DateTimeRange(
    start: DateTime(2026, 2, 10),
    end: DateTime(2026, 2, 12),
  );

  testWidgets('gives the days between the two chosen, in the month of the '
      'range it opened on', (tester) async {
    final range = await pick(
      tester,
      initialRange: initialRange,
      days: [15, 20],
      close: tester.confirmCalendar,
    );

    expect(
      range,
      DateTimeRange(start: DateTime(2026, 2, 15), end: DateTime(2026, 2, 20)),
    );
  });

  testWidgets('gives one chosen day as the range of that day', (tester) async {
    final range = await pick(
      tester,
      initialRange: initialRange,
      days: [15],
      close: tester.confirmCalendar,
    );

    expect(
      range,
      DateTimeRange(start: DateTime(2026, 2, 15), end: DateTime(2026, 2, 15)),
    );
  });

  testWidgets('gives nothing when cancelled after choosing days', (
    tester,
  ) async {
    final range = await pick(
      tester,
      initialRange: initialRange,
      days: [15, 20],
      close: tester.cancelCalendar,
    );

    expect(range, isNull);
  });
}

abstract final class DateRangePickerHarnessKeys extends WidgetKeys {
  static const Key open = ValueKey((DateRangePickerHarnessKeys, #open));
}
