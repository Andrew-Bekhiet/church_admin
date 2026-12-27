import 'package:church_admin/church_admin.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../support/notifications_service_fixture.dart';
import 'notifications_service_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group(
    'Notifications Service =>',
    () {
      setUp(NotificationsServiceFixture.setUp);
      tearDown(resetGlobalProviderContainer);

      group(
        'onBackgroundMessageReceived',
        () {
          test(
            'manualRemotePush',
            () async {
              final remoteMessage = RemoteMessage(
                messageId: '1',
                sentTime: DateTime.now(),
                data: {
                  'senderUID': 'foobar',
                  'title': 'asasa',
                  'body': 'asasas',
                  'type': NotificationType.manualPushRemote.name,
                },
              );

              final expectedNotification = Notification.fromRemoteMessage(
                remoteMessage,
              );

              await NotificationsServiceCallbacks.onBackgroundMessageReceived(
                remoteMessage,
              );

              verify(
                NotificationsStorage.I.writeNotification(expectedNotification),
              );
              verify(
                NotificationsService.I.notify(
                  expectedNotification,
                  notificationDetails:
                      await NotificationsService.notificationsDetailsFor(
                        expectedNotification,
                      ),
                ),
              );
            },
          );

          test(
            'remote',
            () async {
              final remoteMessage = RemoteMessage(
                messageId: '1',
                sentTime: DateTime.now(),
                data: {
                  'senderUID': 'foobar',
                  'type': NotificationType.remote.name,
                },
                notification: const RemoteNotification(
                  body: 'body',
                  title: 'title',
                ),
              );

              final expectedNotification = Notification.fromRemoteMessage(
                remoteMessage,
              );

              await NotificationsServiceCallbacks.onBackgroundMessageReceived(
                remoteMessage,
              );

              verify(
                NotificationsStorage.I.writeNotification(expectedNotification),
              );
              verifyNever(
                (NotificationsService.I as MockNotificationsService).notify(
                  any,
                  notificationDetails: anyNamed('notificationDetails'),
                  id: anyNamed('id'),
                ),
              );
            },
          );

          test(
            'triggerShorebirdUpdate',
            () async {
              final remoteMessage = RemoteMessage(
                messageId: '1',
                sentTime: DateTime.now(),
                data: {
                  'senderUID': 'foobar',
                  'type': NotificationType.triggerShorebirdUpdate.name,
                },
                notification: const RemoteNotification(
                  body: 'body',
                  title: 'title',
                ),
              );

              final expectedNotification = Notification.fromRemoteMessage(
                remoteMessage,
              );

              await NotificationsServiceCallbacks.onBackgroundMessageReceived(
                remoteMessage,
              );

              verifyNever(
                (NotificationsService.I as MockNotificationsService).notify(
                  any,
                  notificationDetails: anyNamed('notificationDetails'),
                  id: anyNamed('id'),
                ),
              );
              verifyNever(
                NotificationsStorage.I.writeNotification(expectedNotification),
              );
            },
          );
        },
      );
    },
  );
}
