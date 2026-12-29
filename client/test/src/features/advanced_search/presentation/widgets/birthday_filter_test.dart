import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/birthday_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  Future<List<String?>> chooseIn<T>(
    WidgetTester tester,
    T choice, {
    required String from,
  }) async {
    final changes = <String?>[];
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: BirthdayFilter(value: from, onChanged: changes.add),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<T>));
    await tester.pumpAndSettle();
    final options = find.byWidgetPredicate(
      (widget) => widget is DropdownMenuItem<T> && widget.value == choice,
    );
    await tester.tap(
      find.descendant(of: options.last, matching: find.byType(Text)),
    );
    await tester.pumpAndSettle();

    return changes;
  }

  testWidgets('a chosen day is written with two digits beside the month', (
    tester,
  ) async {
    final changes = await chooseIn<int?>(tester, 7, from: '11-05');

    expect(changes, ['11-07']);
  });

  testWidgets('a chosen month is written with two digits and keeps any day', (
    tester,
  ) async {
    final changes = await chooseIn<int>(tester, DateTime.march, from: '02-%');

    expect(changes, ['03-%']);
  });
}
