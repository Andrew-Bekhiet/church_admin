import 'dart:collection';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/initialization/application/initialization_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_settings_storage.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_storage.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_cache_manager/file.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

import '../support/notifications_service_fixture.dart';
import 'notifications_service_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<PermissionHandlerPlatform>(
    as: #PermissionHandlerPlatform_,
  ),
  MockSpec<FirebaseMessaging>(),
  MockSpec<NotificationSettings>(),
  MockSpec<FlutterLocalNotificationsPlugin>(),
  MockSpec<AuthBloc>(),
  MockSpec<DatabaseService>(),
  MockSpec<FunctionsService>(),
  MockSpec<InitializationService>(),
  MockSpec<NotificationsStorage>(),
  MockSpec<NotificationsSettingsStorage>(),
  MockSpec<NotificationsService>(),
  MockSpec<BaseCacheManager>(),
  MockSpec<File>(),
])
void main() {
  final now = DateTime.utc(2026, 11, 18);

  TestWidgetsFlutterBinding.ensureInitialized();

  group(
    'Notifications Service =>',
    () {
      setUp(NotificationsServiceFixture.setUp);
      tearDown(resetGlobalProviderContainer);

      group(
        'requestNotificationsPermission =>',
        () {
          test(
            'true',
            () async {
              final unit = NotificationsServiceFixture.createNewUnit();
              addTearDown(unit.dispose);

              await expectLater(
                unit.requestNotificationsPermission(),
                completion(isTrue),
              );

              verifyInOrder([
                PermissionHandlerPlatform.instance.requestPermissions([
                  Permission.notification,
                ]),
                NotificationsServiceFixture.container
                    .read(firebaseMessagingProvider)
                    .requestPermission(),
              ]);
            },
          );

          test(
            '(false: denied device notifications)',
            () async {
              final unit = NotificationsServiceFixture.createNewUnit();
              addTearDown(unit.dispose);

              when(
                (PermissionHandlerPlatform.instance
                        as MockPermissionHandlerPlatform)
                    .requestPermissions(any),
              ).thenAnswer(
                (i) async => {
                  i.positionalArguments[0][0]: PermissionStatus.denied,
                },
              );

              await expectLater(
                unit.requestNotificationsPermission(),
                completion(isFalse),
              );

              verify(
                PermissionHandlerPlatform.instance.requestPermissions([
                  Permission.notification,
                ]),
              );
              verifyNever(
                NotificationsServiceFixture.container
                    .read(firebaseMessagingProvider)
                    .requestPermission(),
              );
            },
          );

          test(
            '(false: denied FCM notifications)',
            () async {
              final unit = NotificationsServiceFixture.createNewUnit();
              addTearDown(unit.dispose);

              final notificationSettings = MockNotificationSettings();
              when(
                notificationSettings.authorizationStatus,
              ).thenReturn(AuthorizationStatus.denied);

              when(
                NotificationsServiceFixture.container
                    .read(firebaseMessagingProvider)
                    .requestPermission(),
              ).thenAnswer(
                (_) async => notificationSettings,
              );

              await expectLater(
                unit.requestNotificationsPermission(),
                completion(isFalse),
              );

              verifyInOrder([
                PermissionHandlerPlatform.instance.requestPermissions([
                  Permission.notification,
                ]),
                NotificationsServiceFixture.container
                    .read(firebaseMessagingProvider)
                    .requestPermission(),
              ]);
            },
          );
        },
      );

      group(
        'notificationsDetailsFor',
        () {
          const imageURL = 'http://example.com/image.jpg';

          setUp(
            () {
              final mockFile = MockFile();
              when(mockFile.path).thenReturn('mockFilePath');

              when(
                NotificationsServiceFixture.container
                    .read(baseCacheManagerProvider)
                    .getSingleFile(imageURL),
              ).thenAnswer((_) async => mockFile);
            },
          );

          tearDown(
            () {
              reset(
                NotificationsServiceFixture.container.read(
                  baseCacheManagerProvider,
                ),
              );
            },
          );

          test(
            'returns correct NotificationDetails',
            () async {
              final notification = Notification(
                id: 'id',
                title: 'title',
                body: 'body',
                senderUID: 'senderUID',
                sentTime: now.subtract(const Duration(minutes: 4)),
                additionalData: const {},
                type: NotificationType.local,
                imageURL: imageURL,
              );

              final notificationDetails =
                  await NotificationsService.notificationsDetailsFor(
                    notification,
                    getPhotoFile: NotificationsServiceFixture.container
                        .read(baseCacheManagerProvider)
                        .getSingleFile,
                  );

              expect(
                notificationDetails.android?.styleInformation,
                isA<BigPictureStyleInformation>(),
              );
              expect(
                (notificationDetails.android!.styleInformation!
                        as BigPictureStyleInformation)
                    .bigPicture
                    .data,
                'mockFilePath',
              );
              expect(
                notificationDetails.iOS?.attachments?.first.filePath,
                'mockFilePath',
              );
            },
          );

          test(
            'returns default if notification has no imageURL',
            () async {
              final notification = Notification(
                id: 'id',
                title: 'title',
                body: 'body',
                senderUID: 'senderUID',
                sentTime: now.subtract(const Duration(minutes: 4)),
                additionalData: const {},
                type: NotificationType.local,
              );

              final notificationDetails =
                  await NotificationsService.notificationsDetailsFor(
                    notification,
                    getPhotoFile: NotificationsServiceFixture.container
                        .read(baseCacheManagerProvider)
                        .getSingleFile,
                  );

              expect(
                notificationDetails,
                NotificationsService.defaultRemoteNotificationsDetails,
              );
            },
          );
        },
      );

      test(
        'notify',
        () async {
          final unit = NotificationsServiceFixture.createNewUnit();
          addTearDown(unit.dispose);

          final notification = Notification(
            id: 'id',
            title: 'title',
            body: 'body',
            senderUID: 'senderUID',
            sentTime: now.subtract(const Duration(minutes: 4)),
            additionalData: HashMap(),
            type: NotificationType.local,
          );

          const notificationDetails = NotificationDetails();

          await unit.notify(
            notification,
            notificationDetails: notificationDetails,
          );

          verify(
            NotificationsServiceFixture.container
                .read(localNotificationsPluginProvider)
                .show(
                  id: notification.hashCode,
                  title: notification.title,
                  body: notification.body,
                  notificationDetails: notificationDetails,
                  payload: notification.id,
                ),
          );

          await unit.notify(
            notification.copyWith(id: 'id2'),
            notificationDetails: notificationDetails,
            id: 1234,
          );

          verify(
            NotificationsServiceFixture.container
                .read(localNotificationsPluginProvider)
                .show(
                  id: 1234,
                  title: notification.title,
                  body: notification.body,
                  notificationDetails: notificationDetails,
                  payload: 'id2',
                ),
          );
        },
      );

      test(
        'pausing/resuming listeners',
        () {
          final unit = NotificationsServiceFixture.createNewUnit();
          addTearDown(unit.dispose);

          expect(unit.isPaused, isTrue);

          unit.pauseListeners();
          expect(unit.isPaused, isTrue);

          unit.resumeListeners();
          expect(unit.isPaused, isFalse);
        },
      );
    },
  );
}
