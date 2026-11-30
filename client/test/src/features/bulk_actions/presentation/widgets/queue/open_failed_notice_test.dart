import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  const whatsappLabels = WhatsappChannelLabels();
  const smsLabels = SmsChannelLabels();

  Future<void> pumpNotice(
    WidgetTester tester, {
    ({String label, Widget icon, VoidCallback onPressed})? sendInstead,
  }) => tester.pumpWidget(
    MaterialUiTestApp.withThemeAndLocale(
      child: OpenFailedNotice(
        title: whatsappLabels.openFailedTitle,
        reason: whatsappLabels.openFailedReason,
        sendInstead: sendInstead,
      ),
    ),
  );

  testWidgets('a notice without an offer offers no other channel', (
    tester,
  ) async {
    await pumpNotice(tester);

    expect(
      find.byKey(OpenFailedNoticeKeys.sendInsteadButton),
      findsNothing,
    );
  });

  testWidgets('a notice with an offer names the channel it sends by instead', (
    tester,
  ) async {
    await pumpNotice(
      tester,
      sendInstead: (
        label: smsLabels.sendInsteadLabel,
        icon: smsLabels.icon,
        onPressed: () {},
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(OpenFailedNoticeKeys.sendInsteadButton),
        matching: find.text(smsLabels.sendInsteadLabel),
      ),
      findsOneWidget,
    );
  });
}
