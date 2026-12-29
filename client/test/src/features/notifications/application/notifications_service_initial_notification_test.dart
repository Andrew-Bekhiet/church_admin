import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/fake_signed_in_auth_repository.dart';
import '../../../fakes/recording_analytics_provider.dart';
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
        'getInitialNotification =>',
        () {
          test(
            'Remote',
            () async {
              final unit = NotificationsServiceFixture.createNewUnit();
              addTearDown(unit.dispose);

              final sentTime = DateTime.utc(2026, 11, 18);

              final initialRemoteMessage = RemoteMessage(
                notification: const RemoteNotification(
                  title: 'title',
                  body: 'body',
                ),
                data: {'aa': 'bb', 'senderUID': 'foobar'},
                messageId: 'foo',
                sentTime: sentTime,
              );

              when(
                NotificationsServiceFixture.container
                    .read(firebaseMessagingProvider)
                    .getInitialMessage(),
              ).thenAnswer((_) async => initialRemoteMessage);

              await expectLater(
                unit.getInitialNotification(),
                completion(
                  Notification(
                    id: 'foo',
                    title: 'title',
                    body: 'body',
                    sentTime: sentTime,
                    senderUID: 'foobar',
                    additionalData: const {'aa': 'bb', 'senderUID': 'foobar'},
                  ),
                ),
              );
            },
          );

          test(
            'Local',
            () async {
              final unit = NotificationsServiceFixture.createNewUnit();
              addTearDown(unit.dispose);

              const notificationId = 'smth';

              final expectedNotification = Notification(
                id: notificationId,
                body: 'body',
                title: 'title',
                sentTime: now,
                senderUID: 'foobar',
              );

              when(
                NotificationsServiceFixture.container
                    .read(localNotificationsPluginProvider)
                    .getNotificationAppLaunchDetails(),
              ).thenAnswer(
                (_) async => const NotificationAppLaunchDetails(
                  true,
                  notificationResponse: NotificationResponse(
                    notificationResponseType:
                        NotificationResponseType.selectedNotification,
                    payload: notificationId,
                  ),
                ),
              );

              when(
                NotificationsServiceFixture.container
                    .read(notificationsStorageProvider)
                    .readNotification(notificationId),
              ).thenAnswer((_) async => expectedNotification);

              await expectLater(
                unit.getInitialNotification(),
                completion(expectedNotification),
              );
            },
          );

          test(
            'onNotificationTapStream',
            () async {
              final onMessageOpenedAppStream =
                  StreamController<RemoteMessage>();
              final onForegroundMessageStream =
                  StreamController<RemoteMessage>();

              final unit = NotificationsService(
                authRepository: FakeSignedInAuthRepository(isSignedIn: true),
                analyticsService: AnalyticsService(
                  [RecordingAnalyticsProvider()],
                  FakeLoggingService(),
                ),
                thisDevicePushRegistration: NotificationsServiceFixture
                    .container
                    .read(
                      thisDevicePushRegistrationProvider,
                    ),
                settings: MockNotificationsSettingsStorage(),
                localNotificationsPlugin: NotificationsServiceFixture.container
                    .read(
                      localNotificationsPluginProvider,
                    ),
                firebaseMessaging: NotificationsServiceFixture.container.read(
                  firebaseMessagingProvider,
                ),
                onMessageOpenedAppStream: onMessageOpenedAppStream.stream,
                onForegroundMessageStream: onForegroundMessageStream.stream,
                storage: NotificationsServiceFixture.container.read(
                  notificationsStorageProvider,
                ),
                currentPlatformService: const CurrentPlatformService(),
                getPhotoFile: NotificationsServiceFixture.container
                    .read(baseCacheManagerProvider)
                    .getSingleFile,
              );
              addTearDown(unit.dispose);
              addTearDown(onMessageOpenedAppStream.close);
              addTearDown(onForegroundMessageStream.close);

              final expectedInitialNotification = Notification(
                id: 'smth',
                body: 'body',
                title: 'title',
                sentTime: now,
                senderUID: 'foobar',
              );

              NotificationsServiceFixture.mockLocalInitialNotification(
                expectedInitialNotification,
              );

              final expectedNotifications = [
                Notification(
                  id: '1',
                  body: 'body',
                  title: 'title',
                  sentTime: now,
                  senderUID: 'foobar',
                  additionalData: const {'senderUID': 'foobar'},
                ),
                Notification(
                  id: '2',
                  body: 'body',
                  title: 'title',
                  sentTime: now,
                  senderUID: 'foobar',
                  additionalData: const {'senderUID': 'foobar'},
                ),
                Notification(
                  id: '3',
                  body: 'body',
                  title: 'title',
                  sentTime: now,
                  senderUID: 'foobar',
                  additionalData: const {'senderUID': 'foobar'},
                ),
              ];

              await expectLater(
                unit.onNotificationTapStream.timeout(
                  const Duration(seconds: 2),
                ),
                emitsError(isA<TimeoutException>()),
              );

              unit.resumeListeners();

              expect(
                unit.onNotificationTapStream,
                emitsInOrder(
                  [expectedInitialNotification, expectedNotifications[1]],
                ),
              );

              onForegroundMessageStream.add(
                RemoteMessage(
                  messageId: '1',
                  sentTime: expectedNotifications[0].sentTime,
                  data: {'senderUID': 'foobar'},
                  notification: const RemoteNotification(
                    body: 'body',
                    title: 'title',
                  ),
                ),
              );

              await Future.delayed(Duration.zero);

              onMessageOpenedAppStream.add(
                RemoteMessage(
                  messageId: '2',
                  sentTime: expectedNotifications[1].sentTime,
                  data: {'senderUID': 'foobar'},
                  notification: const RemoteNotification(
                    body: 'body',
                    title: 'title',
                  ),
                ),
              );
              await Future.delayed(Duration.zero);

              onForegroundMessageStream.add(
                RemoteMessage(
                  messageId: '3',
                  sentTime: expectedNotifications[2].sentTime,
                  data: {'senderUID': 'foobar'},
                  notification: const RemoteNotification(
                    body: 'body',
                    title: 'title',
                  ),
                ),
              );

              await Future.delayed(Duration.zero);

              final localNotificationsPlugin = NotificationsServiceFixture
                  .container
                  .read(
                    localNotificationsPluginProvider,
                  );

              verifyInOrder(
                [
                  localNotificationsPlugin.getNotificationAppLaunchDetails(),
                  localNotificationsPlugin.show(
                    id: expectedNotifications[0].hashCode,
                    title: expectedNotifications[0].title,
                    body: expectedNotifications[0].body,
                    notificationDetails:
                        await NotificationsService.notificationsDetailsFor(
                          expectedNotifications[0],
                          getPhotoFile: NotificationsServiceFixture.container
                              .read(baseCacheManagerProvider)
                              .getSingleFile,
                        ),
                    payload: expectedNotifications[0].id,
                  ),
                  localNotificationsPlugin.show(
                    id: expectedNotifications[2].hashCode,
                    title: expectedNotifications[2].title,
                    body: expectedNotifications[2].body,
                    notificationDetails:
                        await NotificationsService.notificationsDetailsFor(
                          expectedNotifications[2],
                          getPhotoFile: NotificationsServiceFixture.container
                              .read(baseCacheManagerProvider)
                              .getSingleFile,
                        ),
                    payload: expectedNotifications[2].id,
                  ),
                ],
              );
            },
          );
        },
      );
    },
  );
}
