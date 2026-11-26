import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';

void main() {
  testWidgets('the avatar shows the first letter of the name', (tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: RecipientAvatar(
          person: Person(id: 'p1', name: ' مينا عادل'),
        ),
      ),
    );

    expect(
      tester.widget<Text>(find.byKey(RecipientAvatarKeys.initial)).data,
      'م',
    );
  });
}
