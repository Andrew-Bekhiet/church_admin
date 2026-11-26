import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';

void main() {
  const wordsBySecondsLeft = {
    3: 'تلقائيًا بعد ثلاث ثوانٍ',
    2: 'تلقائيًا بعد ثانيتين',
    1: 'تلقائيًا بعد ثانية واحدة',
  };

  for (final MapEntry(key: secondsLeft, value: words)
      in wordsBySecondsLeft.entries) {
    testWidgets('$secondsLeft seconds left read as "$words"', (tester) async {
      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: NextChatCountdownStrip(
            secondsLeft: secondsLeft,
            nextFirstName: 'مارينا',
            onCancel: () {},
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(
              find.byKey(NextChatCountdownStripKeys.secondsLeftInWords),
            )
            .data,
        words,
      );
    });
  }
}
