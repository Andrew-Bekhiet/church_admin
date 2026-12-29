import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service_callbacks.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../support/notifications_service_fixture.dart';
import 'notifications_service_test.mocks.dart';

void main() {
  final now = DateTime.utc(2026, 11, 18);

  TestWidgetsFlutterBinding.ensureInitialized();

  group(
    'Notifications Service =>',
    () {
      setUp(NotificationsServiceFixture.setUp);
      tearDown(resetGlobalProviderContainer);

      group(
        'onBackgroundMessageReceived',
        () {
          late List<Notification> stored;
          late List<Notification> shown;

          setUp(() {
            stored = [];
            shown = [];
            when(
              (NotificationsServiceFixture.container.read(
                notificationsStorageProvider,
              ) as MockNotificationsStorage).writeNotification(any),
            ).thenAnswer(
              (write) async =>
                  stored.add(write.positionalArguments.single as Notification),
            );
            when(
              (NotificationsServiceFixture.container.read(
                notificationsServiceProvider,
              ) as MockNotificationsService).notify(
                any,
                notificationDetails: anyNamed('notificationDetails'),
                id: anyNamed('id'),
              ),
            ).thenAnswer(
              (show) async =>
                  shown.add(show.positionalArguments.single as Notification),
            );
          });

          test('a push an admin wrote is stored and shown', () async {
            final data = {
              'senderUID': 'foobar',
              'title': 'asasa',
              'body': 'asasas',
              'type': 'manualPushRemote',
            };

            await NotificationsServiceCallbacks.onBackgroundMessageReceived(
              RemoteMessage(messageId: '1', sentTime: now, data: data),
            );

            final received = Notification(
              id: '1',
              title: 'asasa',
              body: 'asasas',
              sentTime: now,
              senderUID: 'foobar',
              type: NotificationType.manualPushRemote,
              additionalData: data,
            );
            expect(stored, [received]);
            expect(shown, [received]);
          });

          test(
            'a push the system already showed is only stored',
            () async {
              final data = {'senderUID': 'foobar', 'type': 'remote'};

              await NotificationsServiceCallbacks.onBackgroundMessageReceived(
                RemoteMessage(
                  messageId: '1',
                  sentTime: now,
                  data: data,
                  notification: const RemoteNotification(
                    body: 'body',
                    title: 'title',
                  ),
                ),
              );

              expect(stored, [
                Notification(
                  id: '1',
                  title: 'title',
                  body: 'body',
                  sentTime: now,
                  senderUID: 'foobar',
                  additionalData: data,
                ),
              ]);
              expect(shown, isEmpty);
            },
          );

          test(
            'a push that only triggers an app update is neither stored nor shown',
            () async {
              final remoteMessage = RemoteMessage(
                messageId: '1',
                sentTime: now,
                data: {
                  'senderUID': 'foobar',
                  'type': NotificationType.triggerShorebirdUpdate.name,
                },
                notification: const RemoteNotification(
                  body: 'body',
                  title: 'title',
                ),
              );

              await NotificationsServiceCallbacks.onBackgroundMessageReceived(
                remoteMessage,
              );

              expect(stored, isEmpty);
              expect(shown, isEmpty);
            },
          );
        },
      );
    },
  );
}
