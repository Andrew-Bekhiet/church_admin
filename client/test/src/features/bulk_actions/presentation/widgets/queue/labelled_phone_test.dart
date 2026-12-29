import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/labelled_phone.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  const phone = PhoneContact(id: 'c1', phone: '01000000001', label: 'البيت');

  Future<int> textsShownFor(WidgetTester tester, {String? label}) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: LabelledPhone(label: label, phone: phone.phone),
      ),
    );

    return find
        .descendant(
          of: find.byType(LabelledPhone),
          matching: find.byType(Text),
        )
        .evaluate()
        .length;
  }

  testWidgets('a phone without a label shows the number alone', (
    tester,
  ) async {
    final withoutLabel = await textsShownFor(tester);
    final withLabel = await textsShownFor(tester, label: phone.label);

    expect([withoutLabel, withLabel], [1, 2]);
  });
}
