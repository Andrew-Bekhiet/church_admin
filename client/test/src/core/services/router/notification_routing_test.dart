import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/presentation/widgets/notification_details_dialog.dart';
import 'package:church_admin/src/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../shown_texts.dart';
import 'support/app_routing_harness.dart';

void main() {
  late AppRoutingHarness harness;

  setUp(() => harness = AppRoutingHarness());

  testWidgets(
    'tapping a notification shows its details over the open screen',
    (tester) async {
      final notification = Notification(
        id: 'notification-id',
        title: 'اجتماع الخدام',
        body: 'body',
        sentTime: DateTime(2026),
        senderUID: NotificationsService.localNotificationSenderUID,
      );
      harness.signIn(AppRoutingHarness.approvedUser());
      await harness.pump(tester);
      await harness.open(tester, const SettingsRoute());

      await harness.tapNotification(tester, notification);

      expect(
        tester.textIn(find.byKey(NotificationDetailsDialogKeys.title)),
        notification.title,
      );
      expect(find.byType(SettingsScreen), findsOneWidget);
    },
  );
}
