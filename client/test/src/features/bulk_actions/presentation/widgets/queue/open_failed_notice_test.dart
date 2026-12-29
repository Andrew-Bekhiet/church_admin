import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/open_failed_notice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';
import '../../../../../shown_texts.dart';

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
      tester.textIn(find.byKey(OpenFailedNoticeKeys.sendInsteadButton)),
      smsLabels.sendInsteadLabel,
    );
  });
}
