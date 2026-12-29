import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_identity_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  late EditPersonScreenHarness harness;

  Finder nameInput() => find.descendant(
    of: find.byKey(PersonEditIdentitySectionKeys.nameField),
    matching: find.byType(EditableText),
  );

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('saving without a name moves focus to the name field', (
    tester,
  ) async {
    await harness.open(tester, const CreateBlankPerson());

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(nameInput()).focusNode.hasFocus, isTrue);
  });
}
