import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';
import '../../../../../shown_texts.dart';

void main() {
  testWidgets('picking a date after the field was disposed raises nothing', (
    tester,
  ) async {
    final field = AdvancedFieldController<DateTime?, String>(
      initialValue: null,
    );
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: AdvancedDateField<String>(
            field: field,
            label: 'التاريخ',
            translateError: (error) => error,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TappableInputField<DateTime?>));
    await tester.pumpAndSettle();
    field.dispose();

    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('opening the picker on a future date raises nothing', (
    tester,
  ) async {
    final field = AdvancedFieldController<DateTime?, String>(
      initialValue: DateTime(2100),
    );
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: AdvancedDateField<String>(
            field: field,
            label: 'التاريخ',
            translateError: (error) => error,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TappableInputField<DateTime?>));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a time with single digit minutes shows them padded', (
    tester,
  ) async {
    final field = AdvancedFieldController<DateTime?, PersonEditError>(
      initialValue: DateTime(2024, 1, 2, 3, 5),
    );
    addTearDown(field.dispose);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: AdvancedDateField<PersonEditError>(
              field: field,
              label: 'التاريخ',
              translateError: (error) => '$error',
              withTime: true,
            ),
          ),
        ),
      ),
    );

    expect(
      tester.textIn(find.byKey(AdvancedDateFieldKeys.value)),
      contains('3:05'),
    );
  });
}
