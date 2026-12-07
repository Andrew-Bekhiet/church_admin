import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreNotificationRouter', () {
    final pushNotification = Notification(
      id: 'notification-1',
      title: 'Title',
      body: 'Body',
      sentTime: DateTime.utc(2026, 12, 1, 10),
      senderUID: 'sender-1',
    );

    test('a push of Church Admin itself is left to the old dialog', () {
      final handled = CoreNotificationRouter.maybeOpenFor(
        pushNotification.copyWith(additionalData: const {'code': 'attendance'}),
      );

      expect(handled, isFalse);
    });

    test('a Core push is left to the old dialog while no screen shows it', () {
      final handled = CoreNotificationRouter.maybeOpenFor(
        pushNotification.copyWith(
          additionalData: const {'code': 'coreSomethingNew'},
        ),
      );

      expect(handled, isFalse);
    });
  });
}
