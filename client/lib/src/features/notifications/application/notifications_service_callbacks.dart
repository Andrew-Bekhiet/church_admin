import 'dart:async';

import 'package:church_admin/main.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/birthday_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_analysis/data/models/aggregate_data.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/initialization/application/initialization_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_open_source.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Person;

class NotificationsServiceCallbacks {
  @pragma('vm:entry-point')
  static Future<void> onBackgroundMessageReceived(RemoteMessage message) async {
    await globalProviderContainer
        .read(initializationServiceProvider)
        .initialize();

    final notification = Notification.fromRemoteMessage(
      message,
      platform: globalProviderContainer
          .read(currentPlatformServiceProvider)
          .effectiveValue,
    );

    if (notification.type == NotificationType.triggerShorebirdUpdate) {
      return;
    }

    await globalProviderContainer
        .read(notificationsStorageProvider)
        .writeNotification(notification);

    if (notification.type == NotificationType.manualPushRemote) {
      await globalProviderContainer
          .read(notificationsServiceProvider)
          .notify(
            notification,
            notificationDetails:
                await NotificationsService.notificationsDetailsFor(
                  notification,
                  getPhotoFile: (url) => globalProviderContainer
                      .read(baseCacheManagerProvider)
                      .getSingleFile(url),
                ),
          );
    }
  }

  @pragma('vm:entry-point')
  static Future<void> onBackgroundNotificationTap(
    NotificationResponse response,
  ) async {
    await main();
    await onForegroundNotificationTap(response);
  }

  @pragma('vm:entry-point')
  static Future<void> onForegroundNotificationTap(
    NotificationResponse response,
  ) async {
    final notificationId = response.payload;

    if (notificationId == null) return;

    final notification = await globalProviderContainer
        .read(notificationsStorageProvider)
        .readNotification(
          notificationId,
        );

    if (notification == null) return;

    globalProviderContainer
        .read(analyticsServiceProvider)
        .track(
          NotificationOpen(
            notification,
            source: NotificationOpenSource.localTap,
          ),
        );
    globalProviderContainer
        .read(notificationsServiceProvider)
        .addForegroundNotificationTap(notification);
  }

  @visibleForTesting
  static Future<void> showNotification({
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String title,
    required LocalNotificationType type,
    required AdvancedQuery query,
  }) async {
    await globalProviderContainer
        .read(initializationServiceProvider)
        .initialize();

    await globalProviderContainer.read(authBlocProvider).loaded;

    if (!globalProviderContainer.read(authBlocProvider).isApproved) return;

    final persons = await globalProviderContainer
        .read(databaseServiceProvider)
        .advancedQueryParser
        .createPaginatableStream(query)
        .first;

    if (persons.isEmpty) return;

    globalProviderContainer
        .read(analyticsServiceProvider)
        .track(
          NotificationReminderFire(
            reminderType: type.name,
            personCount: persons.length,
          ),
        );

    final notification = makeNotificationWith(
      persons: persons,
      title: title,
      additionalData: {
        'query': query.toJson(),
      },
    );

    await globalProviderContainer
        .read(notificationsStorageProvider)
        .writeNotification(notification);

    await globalProviderContainer
        .read(notificationsServiceProvider)
        .notify(
          notification,
          id: type.index,
          notificationDetails: NotificationDetails(
            android: androidNotificationDetailsFor(
              channelId,
              channelName,
              channelDescription: channelDescription,
              body: notification.body,
              icon: type == LocalNotificationType.birthday
                  ? 'birthday'
                  : 'warning_notification',
            ),
          ),
        );
  }

  @visibleForTesting
  static Notification makeNotificationWith({
    required String title,
    required Iterable<Viewable> persons,
    Map<String, dynamic>? additionalData,
  }) {
    return Notification(
      id: DateTime.now().toIso8601String(),
      senderUID: NotificationsService.localNotificationSenderUID,
      body: persons
          .map((p) => p.name)
          .join(t.notifications.reminders.namesSeparator),
      title: title,
      sentTime: DateTime.now(),
      type: NotificationType.local,
      additionalData: additionalData,
    );
  }

  @visibleForTesting
  static AndroidNotificationDetails androidNotificationDetailsFor(
    String channelId,
    String channelName, {
    required String channelDescription,
    required String body,
    String icon = 'warning_notification',
  }) {
    return AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      icon: icon,
      autoCancel: false,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.secret,
      showWhen: false,
      styleInformation: BigTextStyleInformation(body),
    );
  }

  static AdvancedQuery _createAdvQueryWith({
    required String name,
    required FieldMetadata field,
    required FieldMetadata aggField,
    required DateTime value,
  }) {
    return AdvancedQuery(
      name: name,
      queryableType: AdvancedQueriesMetadata().person,
      filters: [
        Filter(
          field,
          LogicalOperator.and,
          [
            Filter(
              LastRecordedByInfoFields().time,
              PrimitiveOperator.isNull,
              false,
            ),
            Filter(
              LastRecordedByInfoFields().time,
              DateTimeOperator.isBefore,
              value,
            ),
          ],
        ),
      ],
      orderBy: [
        OrderBy(
          field: aggField.redirectTo(
            AggregateDataFields().max.redirectTo(
              LastRecordedByInfoFields().time,
            ),
          ),
          value: OrderByValue.desc,
        ),
        OrderBy(field: LastRecordedByInfoFields().time),
      ],
    );
  }

  @pragma('vm:entry-point')
  static Future<void> showKodasNotification() {
    final date = DateTime.now().subtract(const Duration(days: 7));

    final query = _createAdvQueryWith(
      name: t.notifications.reminders.kodas.channelName,
      field: PersonFields().kodasHistory,
      aggField: PersonFields().kodasHistoryAggregate,
      value: date,
    );

    return showNotification(
      channelId: 'Kodas',
      channelName: t.notifications.reminders.kodas.channelName,
      channelDescription: t.notifications.reminders.kodas.channelName,
      title: t.notifications.reminders.kodas.channelName,
      type: LocalNotificationType.kodas,
      query: query,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> showAttendanceNotification() {
    final query = _createAdvQueryWith(
      name: t.notifications.reminders.attendance.queryName,
      field: PersonFields().attendanceHistory,
      aggField: PersonFields().attendanceHistoryAggregate,
      value: DateTime.now().subtract(const Duration(days: 7)),
    );

    return showNotification(
      channelId: 'Attendance',
      channelName: t.notifications.reminders.attendance.channelName,
      channelDescription: t.notifications.reminders.attendance.channelName,
      title: t.notifications.reminders.attendance.queryName,
      type: LocalNotificationType.attendance,
      query: query,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> showVisitNotification() {
    final date = DateTime.now().subtract(const Duration(days: 20));

    final query = _createAdvQueryWith(
      name: t.notifications.reminders.visit.queryName,
      field: PersonFields().visitHistory,
      aggField: PersonFields().visitHistoryAggregate,
      value: date,
    );

    return showNotification(
      channelId: 'Visit',
      channelName: t.notifications.reminders.visit.channelName,
      channelDescription: t.notifications.reminders.visit.channelName,
      title: t.notifications.reminders.visit.queryName,
      type: LocalNotificationType.visit,
      query: query,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> showConfessionNotification() {
    final query = _createAdvQueryWith(
      name: t.notifications.reminders.confession.queryName,
      field: PersonFields().confessionHistory,
      aggField: PersonFields().confessionHistoryAggregate,
      value: DateTime.now().subtract(const Duration(days: 7)),
    );

    return showNotification(
      channelId: 'Confession',
      channelName: t.notifications.reminders.confession.channelName,
      channelDescription: t.notifications.reminders.confession.channelName,
      title: t.notifications.reminders.confession.queryName,
      type: LocalNotificationType.confession,
      query: query,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> showBirthDayNotification() {
    final now = DateTime.now();

    final query = AdvancedQuery(
      name: t.notifications.reminders.birthday.queryName,
      queryableType: AdvancedQueriesMetadata().person,
      filters: [
        Filter(
          PersonFields().birthday,
          BirthdayOperator.equals,
          BirthdayOperator.valueFormat.format(now),
        ),
      ],
      orderBy: [
        OrderBy(field: PersonFields().birthdate),
        OrderBy(field: PersonFields().name),
      ],
    );

    return showNotification(
      channelId: 'Birthday',
      channelName: t.notifications.reminders.birthday.channelName,
      channelDescription: t.notifications.reminders.birthday.channelName,
      title: t.notifications.reminders.birthday.queryName,
      type: LocalNotificationType.birthday,
      query: query,
    );
  }
}

@visibleForTesting
enum LocalNotificationType {
  birthday,
  kodas,
  attendance,
  confession,
  visit,
}
