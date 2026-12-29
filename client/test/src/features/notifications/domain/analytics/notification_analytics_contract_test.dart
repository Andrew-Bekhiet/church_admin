import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_open_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('notification analytics contract', () {
    final notification = Notification(
      id: 'n1',
      title: 'تذكير',
      body: 'محتوى',
      sentTime: DateTime(2026, 10, 23),
      senderUID: 'u1',
      type: NotificationType.manualPushRemote,
      imageURL: 'https://example.com/image.png',
      additionalData: const {'query': '{}'},
    );

    const reminderPersonCount = 4;

    final contracts = <(AnalyticsEvent, String, Json)>[
      (
        NotificationOpen(
          notification,
          source: NotificationOpenSource.fcmOpenedApp,
        ),
        'notification:notification_open',
        {
          'source': 'fcmOpenedApp',
          'notification_type': 'manualPushRemote',
          'has_image': true,
          'has_query': true,
        },
      ),
      (
        NotificationSearchResultsOpen(notification),
        'notification:search_results_open',
        {'notification_type': 'manualPushRemote'},
      ),
      (
        const NotificationPermissionRequest(isGranted: true),
        'notification:permission_request',
        {'is_granted': true},
      ),
      (
        const NotificationReminderFire(
          reminderType: 'kodas',
          personCount: reminderPersonCount,
        ),
        'notification:reminder_fire',
        {'reminder_type': 'kodas', 'person_count': reminderPersonCount},
      ),
    ];

    for (final (event, expectedName, expectedProperties) in contracts) {
      test('$expectedName sends ${expectedProperties.keys.join(', ')}', () {
        expect(event.name, expectedName);
        expect(event.properties, expectedProperties);
      });
    }

    test('opening a plain local notification reports no image or query', () {
      expect(
        NotificationOpen(
          Notification(
            id: 'n2',
            title: 'تذكير',
            body: 'محتوى',
            sentTime: DateTime(2026, 10, 23),
            senderUID: 'u1',
            type: NotificationType.local,
          ),
          source: NotificationOpenSource.localTap,
        ).properties,
        {
          'source': 'localTap',
          'notification_type': 'local',
          'has_image': false,
          'has_query': false,
        },
      );
    });
  });
}
