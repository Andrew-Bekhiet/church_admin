import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/date_time_range_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../support/calendar_dialog_tester.dart';

void main() {
  final formKey = GlobalKey<FormState>();
  late DateTimeRange? savedFormRange;

  final savedRange = DateTimeRange(
    start: DateTime(2026, 2, 10),
    end: DateTime(2026, 2, 12),
  );

  Future<void> openCalendar(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: DateTimeRangeField(
                label: 'الفترة',
                initialValue: savedRange,
                onSaved: (range) => savedFormRange = range,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(DateTimeRangeFieldKeys.self));
    await tester.pumpAndSettle();
  }

  DateTimeRange? saveFormAndReadRange() {
    formKey.currentState?.save();

    return savedFormRange;
  }

  final rangesByDays = <List<int>, DateTimeRange>{
    [15, 20]: DateTimeRange(
      start: DateTime(2026, 2, 15),
      end: DateTime(2026, 2, 20),
    ),
    [15]: DateTimeRange(
      start: DateTime(2026, 2, 15),
      end: DateTime(2026, 2, 15),
    ),
  };
  for (final MapEntry(key: days, value: range) in rangesByDays.entries) {
    testWidgets('confirming the days $days gives the field their range', (
      tester,
    ) async {
      await openCalendar(tester);
      await tester.chooseDays(days);
      await tester.confirmCalendar();

      expect(saveFormAndReadRange(), range);
    });
  }

  testWidgets('cancelling keeps the range the field had', (tester) async {
    await openCalendar(tester);
    await tester.chooseDays([15, 20]);
    await tester.cancelCalendar();

    expect(saveFormAndReadRange(), savedRange);
  });
}
