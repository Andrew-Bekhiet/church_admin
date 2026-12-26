import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const openKey = Key('open');

  Future<DateTimeRange?> pick(
    WidgetTester tester, {
    required DateTimeRange initialRange,
    required List<int> days,
    required String Function(MaterialLocalizations localizations) thenPress,
  }) async {
    DateTimeRange? range;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: openKey,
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
    await tester.tap(find.text(thenPress(localizations).toUpperCase()));
    await tester.pumpAndSettle();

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
      thenPress: (localizations) => localizations.okButtonLabel,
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
      thenPress: (localizations) => localizations.okButtonLabel,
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
      thenPress: (localizations) => localizations.cancelButtonLabel,
    );

    expect(range, isNull);
  });
}
