import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const openKey = Key('open');
  final lastMonth = DateUtils.addMonthsToMonthDate(DateTime.now(), -1);
  final initialRange = DateTimeRange(
    start: DateTime(lastMonth.year, lastMonth.month, 10),
    end: DateTime(lastMonth.year, lastMonth.month, 12),
  );

  Future<CustomRangePickOutcome?> pick(
    WidgetTester tester, {
    required List<int> days,
  }) async {
    CustomRangePickOutcome? outcome;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: openKey,
              onPressed: () async =>
                  outcome = await CustomRangePicker.show(context, initialRange),
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      ),
    );
    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(openKey)),
    );
    await tester.tap(find.byKey(openKey));
    await tester.pumpAndSettle();
    for (final day in days) {
      await tester.tap(find.text('$day'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(localizations.okButtonLabel.toUpperCase()));
    await tester.pumpAndSettle();

    return outcome;
  }

  testWidgets('gives the days between the two chosen', (tester) async {
    final outcome = await pick(tester, days: [15, 20]);

    expect(
      outcome,
      isA<CustomRangePicked>().having(
        (picked) => (picked.range.start.day, picked.range.end.day),
        'days',
        (15, 20),
      ),
    );
  });

  testWidgets('counts one chosen day as cancelled', (tester) async {
    final outcome = await pick(tester, days: [15]);

    expect(outcome, isA<CustomRangePickCancelled>());
  });
}
