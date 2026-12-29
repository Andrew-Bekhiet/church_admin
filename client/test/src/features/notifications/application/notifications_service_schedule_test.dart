import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service_callbacks.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_setting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../support/notifications_service_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group(
    'Notifications Service =>',
    () {
      setUp(NotificationsServiceFixture.setUp);
      tearDown(resetGlobalProviderContainer);

      group(
        'Schedule Notifications',
        () {
          test(
            'scheduleBirthDayNotification',
            () async {
              MethodCall? capturedCall;
              NotificationsServiceFixture.setUpAlarmManagerPlatformChannel((
                call,
              ) async {
                capturedCall = call;

                return true;
              });

              final unit = NotificationsServiceFixture.createNewUnit();

              const notificationSetting = NotificationSetting(
                hours: 4,
                minutes: 5,
                intervalInDays: 2,
              );
              await unit.scheduleBirthDayNotification(notificationSetting);

              verify(
                NotificationsServiceFixture.container
                    .read(notificationsSettingsProvider)
                    .setBirthDayTime(
                      notificationSetting,
                    ),
              );

              expect(capturedCall, isNotNull);
              expect(capturedCall!.method, 'Alarm.periodic');
              expect(
                capturedCall!.arguments,
                NotificationsServiceFixture.callArgumentsMatchFor(
                  intervalInMilliseconds:
                      NotificationsServiceFixture.twoDaysInMilliseconds,
                  name: 'BirthDay',
                  callback:
                      NotificationsServiceCallbacks.showBirthDayNotification,
                ),
              );
            },
          );

          test(
            'scheduleAttendanceNotification',
            () async {
              MethodCall? capturedCall;
              NotificationsServiceFixture.setUpAlarmManagerPlatformChannel((
                call,
              ) async {
                capturedCall = call;

                return true;
              });

              final unit = NotificationsServiceFixture.createNewUnit();

              const notificationSetting = NotificationSetting(
                hours: 4,
                minutes: 5,
                intervalInDays: 2,
              );
              await unit.scheduleAttendanceNotification(notificationSetting);

              verify(
                NotificationsServiceFixture.container
                    .read(notificationsSettingsProvider)
                    .setAttendanceTime(
                      notificationSetting,
                    ),
              );

              expect(capturedCall, isNotNull);
              expect(capturedCall!.method, 'Alarm.periodic');
              expect(
                capturedCall!.arguments,
                NotificationsServiceFixture.callArgumentsMatchFor(
                  intervalInMilliseconds:
                      NotificationsServiceFixture.twoDaysInMilliseconds,
                  name: 'Attendance',
                  callback:
                      NotificationsServiceCallbacks.showAttendanceNotification,
                ),
              );
            },
          );

          test(
            'scheduleKodasNotification',
            () async {
              MethodCall? capturedCall;
              NotificationsServiceFixture.setUpAlarmManagerPlatformChannel((
                call,
              ) async {
                capturedCall = call;

                return true;
              });

              final unit = NotificationsServiceFixture.createNewUnit();

              const notificationSetting = NotificationSetting(
                hours: 4,
                minutes: 5,
                intervalInDays: 2,
              );
              await unit.scheduleKodasNotification(notificationSetting);

              verify(
                NotificationsServiceFixture.container
                    .read(notificationsSettingsProvider)
                    .setKodasTime(
                      notificationSetting,
                    ),
              );

              expect(capturedCall, isNotNull);
              expect(capturedCall!.method, 'Alarm.periodic');
              expect(
                capturedCall!.arguments,
                NotificationsServiceFixture.callArgumentsMatchFor(
                  intervalInMilliseconds:
                      NotificationsServiceFixture.twoDaysInMilliseconds,
                  name: 'Kodas',
                  callback: NotificationsServiceCallbacks.showKodasNotification,
                ),
              );
            },
          );

          test(
            'scheduleConfessionNotification',
            () async {
              MethodCall? capturedCall;
              NotificationsServiceFixture.setUpAlarmManagerPlatformChannel((
                call,
              ) async {
                capturedCall = call;

                return true;
              });

              final unit = NotificationsServiceFixture.createNewUnit();

              const notificationSetting = NotificationSetting(
                hours: 4,
                minutes: 5,
                intervalInDays: 2,
              );
              await unit.scheduleConfessionNotification(notificationSetting);

              verify(
                NotificationsServiceFixture.container
                    .read(notificationsSettingsProvider)
                    .setConfessionTime(
                      notificationSetting,
                    ),
              );

              expect(capturedCall, isNotNull);
              expect(capturedCall!.method, 'Alarm.periodic');
              expect(
                capturedCall!.arguments,
                NotificationsServiceFixture.callArgumentsMatchFor(
                  intervalInMilliseconds:
                      NotificationsServiceFixture.twoDaysInMilliseconds,
                  name: 'Confession',
                  callback:
                      NotificationsServiceCallbacks.showConfessionNotification,
                ),
              );
            },
          );
        },
      );
    },
  );
}
