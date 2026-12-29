import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/next_chat_countdown_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  final wordsBySecondsLeft = {
    1: 'ثانية واحدة',
    2: 'ثانيتين',
    3: '${3.inArabicDigits} ثوانٍ',
    10: '${10.inArabicDigits} ثوانٍ',
    11: '${11.inArabicDigits} ثانية',
    100: '${100.inArabicDigits} ثانية',
  };

  for (final MapEntry(key: secondsLeft, value: words)
      in wordsBySecondsLeft.entries) {
    testWidgets('$secondsLeft seconds left end in "$words"', (tester) async {
      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: NextChatCountdownStrip(
            secondsLeft: secondsLeft,
            nextFirstName: 'مارينا',
            nextChatDelay: MessageRunCubit.nextChatDelay,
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
        endsWith(words),
      );
    });
  }
}
