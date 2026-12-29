import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_range_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../support/calendar_dialog_tester.dart';

void main() {
  final savedRange = DateTimeRange(
    start: DateTime(2026, 2, 10),
    end: DateTime(2026, 2, 12),
  );

  late AdvancedFieldController<DateTimeRange?, String> field;

  setUp(() => field = AdvancedFieldController(initialValue: savedRange));

  tearDown(() => field.dispose());

  Future<void> openCalendar(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: AdvancedDateRangeField<String>(
              field: field,
              label: 'الصلاحية',
              translateError: (error) => error,
              firstDate: DateTime(2026),
              lastDate: DateTime(2026, 12, 31),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(AdvancedDateRangeFieldKeys.self));
    await tester.pumpAndSettle();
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

      expect(field.fieldValue, range);
    });
  }

  testWidgets('cancelling keeps the range the field had', (tester) async {
    await openCalendar(tester);
    await tester.chooseDays([15, 20]);
    await tester.cancelCalendar();

    expect(field.fieldValue, savedRange);
  });
}
