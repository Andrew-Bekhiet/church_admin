import 'dart:async';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service_callbacks.dart';
import 'package:church_admin/src/features/notifications/application/this_device_push_registration.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_settings_storage.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_storage.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_open_source.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_setting.dart';
import 'package:file/file.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:permission_handler/permission_handler.dart';
import 'package:rxdart/rxdart.dart';

class NotificationsService extends BlocObserver {
  static NotificationsService get I =>
      globalProviderContainer.read(notificationsServiceProvider);

  static const String localNotificationSenderUID =
      'LOCAL_NOTIFICATION_SENDER_UID';

  static const AndroidNotificationDetails _defaultAndroidNotificationDetails =
      AndroidNotificationDetails(
        'Others',
        'أخرى',
        importance: Importance.max,
        priority: Priority.high,
      );

  static const DarwinNotificationDetails _defaultIOSNotificationDetails =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentList: true,
        interruptionLevel: InterruptionLevel.active,
      );

  static const NotificationDetails defaultRemoteNotificationsDetails =
      NotificationDetails(
        android: _defaultAndroidNotificationDetails,
        iOS: _defaultIOSNotificationDetails,
      );

  static Future<NotificationDetails> notificationsDetailsFor(
    Notification notification, {
    required Future<File> Function(String url) getPhotoFile,
  }) async {
    if (notification.imageURL case final imageURL?) {
      final photo = await getPhotoFile(imageURL);

      return NotificationDetails(
        android: AndroidNotificationDetails(
          _defaultAndroidNotificationDetails.channelId,
          _defaultAndroidNotificationDetails.channelName,
          importance: _defaultAndroidNotificationDetails.importance,
          priority: _defaultAndroidNotificationDetails.priority,
          styleInformation: BigPictureStyleInformation(
            FilePathAndroidBitmap(photo.path),
          ),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: _defaultIOSNotificationDetails.presentAlert,
          presentBadge: _defaultIOSNotificationDetails.presentBadge,
          presentSound: _defaultIOSNotificationDetails.presentSound,
          presentList: _defaultIOSNotificationDetails.presentList,
          interruptionLevel: _defaultIOSNotificationDetails.interruptionLevel,
          attachments: [
            DarwinNotificationAttachment(photo.path),
          ],
        ),
      );
    }

    return defaultRemoteNotificationsDetails;
  }

  final NotificationsSettingsStorage _settings;
  final CurrentPlatformService _currentPlatformService;
  final Future<File> Function(String url) _getPhotoFile;
  final NotificationsStorage _storage;
  final FirebaseMessaging _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin;

  final AuthRepository _authRepository;
  final AnalyticsService _analyticsService;
  final ThisDevicePushRegistration _thisDevicePushRegistration;

  final BehaviorSubject<bool> _isPausedSubject = BehaviorSubject.seeded(true);
  bool _isDisposed = false;

  final BehaviorSubject<Notification> _foregroundNotificationsStreamController =
      BehaviorSubject();

  late final StreamSubscription<Notification> _onMessageOpenedAppSubscription;
  late final StreamSubscription<Notification> _onForegroundMessageSubscription;

  late final Stream<Notification> onNotificationTapStream =
      getInitialNotification()
          .asStream()
          .switchMap(
            (initial) async* {
              if (initial != null) {
                _analyticsService.track(
                  NotificationOpen(
                    initial,
                    source: NotificationOpenSource.coldStart,
                  ),
                );
                yield initial;
              }

              yield* _foregroundNotificationsStreamController.stream;
            },
          )
          .delayWhen(
            (_) => _isPausedSubject.where((isPaused) => !isPaused),
          )
          .asBroadcastStream();

  bool get isPaused => _isPausedSubject.value;

  NotificationsService({
    required this._firebaseMessaging,
    required this._localNotificationsPlugin,
    required Stream<RemoteMessage> onForegroundMessageStream,
    required Stream<RemoteMessage> onMessageOpenedAppStream,
    required this._authRepository,
    required this._analyticsService,
    required this._thisDevicePushRegistration,
    required this._storage,
    required this._settings,
    required this._currentPlatformService,
    required this._getPhotoFile,
  }) {
    //
    _onForegroundMessageSubscription = onForegroundMessageStream
        .map(_notificationFrom)
        .doOnData(_storage.writeNotification)
        .listen(_onForegroundMessage);

    _onMessageOpenedAppSubscription = onMessageOpenedAppStream
        .map(_notificationFrom)
        .doOnData(
          (notification) => _analyticsService.track(
            NotificationOpen(
              notification,
              source: NotificationOpenSource.fcmOpenedApp,
            ),
          ),
        )
        .listen(addForegroundNotificationTap);
  }

  Notification _notificationFrom(RemoteMessage message) =>
      Notification.fromRemoteMessage(
        message,
        platform: _currentPlatformService.effectiveValue,
      );

  Future<void> _onForegroundMessage(Notification notification) async {
    await notify(
      notification,
      notificationDetails: await notificationsDetailsFor(
        notification,
        getPhotoFile: _getPhotoFile,
      ),
    );
  }

  void addForegroundNotificationTap(Notification notification) {
    _foregroundNotificationsStreamController.add(notification);
  }

  void pauseListeners() {
    _isPausedSubject.add(true);
  }

  void resumeListeners() {
    _isPausedSubject.add(false);
  }

  Future<Notification?> getInitialNotification() async {
    final remoteMessage = await _firebaseMessaging.getInitialMessage();

    if (remoteMessage != null) {
      return _notificationFrom(remoteMessage);
    }

    final notificationResponse =
        (await _localNotificationsPlugin.getNotificationAppLaunchDetails())
            ?.notificationResponse;
    final localNotificationId = notificationResponse?.payload;

    if (localNotificationId == null) return null;

    return _storage.readNotification(localNotificationId);
  }

  Future<void> scheduleBirthDayNotification([
    NotificationSetting? notificationSetting,
  ]) {
    return _scheduleNotification(
      code: 'BirthDay'.hashCode,
      callback: NotificationsServiceCallbacks.showBirthDayNotification,
      settingsCallback: _settings.setBirthDayTime,
      notificationSetting:
          notificationSetting ??
          const NotificationSetting(hours: 11, minutes: 0, intervalInDays: 1),
    );
  }

  Future<void> scheduleAttendanceNotification([
    NotificationSetting? notificationSetting,
  ]) {
    return _scheduleNotification(
      code: 'Attendance'.hashCode,
      callback: NotificationsServiceCallbacks.showAttendanceNotification,
      settingsCallback: _settings.setAttendanceTime,
      notificationSetting:
          notificationSetting ??
          const NotificationSetting(hours: 11, minutes: 0, intervalInDays: 7),
    );
  }

  Future<void> scheduleKodasNotification([
    NotificationSetting? notificationSetting,
  ]) {
    return _scheduleNotification(
      code: 'Kodas'.hashCode,
      callback: NotificationsServiceCallbacks.showKodasNotification,
      settingsCallback: _settings.setKodasTime,
      notificationSetting:
          notificationSetting ??
          const NotificationSetting(hours: 11, minutes: 0, intervalInDays: 7),
    );
  }

  Future<void> scheduleConfessionNotification([
    NotificationSetting? notificationSetting,
  ]) {
    return _scheduleNotification(
      code: 'Confession'.hashCode,
      callback: NotificationsServiceCallbacks.showConfessionNotification,
      settingsCallback: _settings.setConfessionTime,
      notificationSetting:
          notificationSetting ??
          const NotificationSetting(hours: 11, minutes: 0, intervalInDays: 7),
    );
  }

  Future<void> _scheduleNotification({
    required int code,
    required VoidCallback callback,
    required Future<void> Function(NotificationSetting) settingsCallback,
    required NotificationSetting notificationSetting,
  }) async {
    if (!_currentPlatformService.isAndroid) return;

    final permissionStatus = await Permission.scheduleExactAlarm.request();
    final exactAlarmPermission = permissionStatus.isGranted;

    await settingsCallback(notificationSetting);

    final startAt = DateTime.now().replaceTimeOfDay(
      TimeOfDay(
        hour: notificationSetting.hours,
        minute: notificationSetting.minutes,
      ),
    );

    await AndroidAlarmManager.periodic(
      Duration(days: notificationSetting.intervalInDays),
      code,
      callback,
      startAt: startAt,
      exact: exactAlarmPermission,
      allowWhileIdle: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
  }

  Future<void> scheduleDefaultNotifications() async {
    await scheduleBirthDayNotification();
    await scheduleKodasNotification();
    await scheduleAttendanceNotification();
    await scheduleConfessionNotification();
  }

  Future<void> notify(
    Notification notification, {
    int? id,
    NotificationDetails? notificationDetails,
  }) async {
    await _localNotificationsPlugin.show(
      id: id ?? notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: notificationDetails,
      payload: notification.id,
    );
  }

  Future<bool> requestNotificationsPermission() async {
    final notificationPermissionStatus = await Permission.notification
        .request();
    if (notificationPermissionStatus == PermissionStatus.granted ||
        notificationPermissionStatus == PermissionStatus.limited) {
      final fcmPermission = await _firebaseMessaging.requestPermission();

      return fcmPermission.authorizationStatus ==
              AuthorizationStatus.authorized ||
          fcmPermission.authorizationStatus == AuthorizationStatus.provisional;
    }

    return false;
  }

  Future<bool> _requestAndTrackNotificationsPermission() async {
    final isGranted = await requestNotificationsPermission();

    _analyticsService.track(
      NotificationPermissionRequest(isGranted: isGranted),
    );

    return isGranted;
  }

  @override
  Future<void> onTransition(
    Bloc<Object?, Object?> bloc,
    Transition<Object?, Object?> transition,
  ) async {
    super.onTransition(bloc, transition);

    if (bloc is! AuthBloc || transition is! Transition<AuthEvent, AuthState>) {
      return;
    }

    final nextState = transition.nextState.unwrapped;
    final currentState = transition.currentState.unwrapped;
    final enteredUnauthenticated =
        currentState is! AuthUnauthenticated &&
        nextState is AuthUnauthenticated;

    if (enteredUnauthenticated) await _thisDevicePushRegistration.stop();

    if (currentState is! AuthAuthenticated && nextState is AuthAuthenticated) {
      await _thisDevicePushRegistration.maybeRegisterOnceGranted(
        _requestPermissionThenMaybeScheduleDefaults(currentState),
      );
    }
  }

  Future<bool> _requestPermissionThenMaybeScheduleDefaults(
    AuthState currentState,
  ) async {
    final isGranted = await _requestAndTrackNotificationsPermission();
    final sessionOutlivedThePrompt = _authRepository.isSignedIn && !_isDisposed;
    if (isGranted && currentState is! AuthInitial && sessionOutlivedThePrompt) {
      await scheduleDefaultNotifications();
    }

    return isGranted;
  }

  Future<void> dispose() async {
    _isDisposed = true;
    _thisDevicePushRegistration.dispose();
    await _isPausedSubject.close();
    await _onMessageOpenedAppSubscription.cancel();
    await _onForegroundMessageSubscription.cancel();
  }
}
