import 'dart:async';

import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/access_change_cache_wiper_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/analytics_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/android_alarm_manager_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/bloc_observer_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/device_info_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/feature_flags_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/firebase_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/flutter_local_notifications_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/image_url_cache_migration_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:church_admin/src/features/initialization/data/repos/intl_locale_messages_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/legacy_tile_cache_deletion_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/logging_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/logging_sync_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/package_info_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/sembast_init.dart';
import 'package:church_admin/src/features/initialization/data/repos/web_navigation_init.dart';
import 'package:riverpod/riverpod.dart';

final initializationServiceProvider = Provider<InitializationService>(
  InitializationService.new,
);

class InitializationService {
  static InitializationService get I =>
      globalProviderContainer.read(initializationServiceProvider);

  final Ref _ref;
  final Completer<void> _initializationCompleter = Completer();
  bool _isInitialized = false;

  Set<Initializer> get steps => const {
    WebNavigationInit(),
    LoggingInit(),
    AnalyticsInit(),
    PackageInfoInit(),
    DeviceInfoInit(),
    SembastInit(),
    FirebaseInit(
      kEmulatorsHost: String.fromEnvironment('FIREBASE_EMULATORS_HOST'),
      mapLocalhostToAndroidEmulatorHost: bool.fromEnvironment(
        'FIREBASE_EMULATORS_MAP_LOCALHOST_ON_ANDROID',
        defaultValue: true,
      ),
    ),
    FeatureFlagsInit(),
    LegacyTileCacheDeletionInit(),
    IntlLocaleMessagesInit(),
    AndroidAlarmManagerInit(),
    FlutterLocalNotificationsInit(),
    BlocObserverInit(),
    LoggingSyncInit(),
    ImageUrlCacheMigrationInit(),
    AccessChangeCacheWiperInit(),
  };

  InitializationService(this._ref);

  Future<void> initialize() async {
    if (_isInitialized) return _initializationCompleter.future;

    _isInitialized = true;

    final List<(Initializer, Object, StackTrace)> exceptions = [];

    for (final step in steps) {
      try {
        await step.initialize(_ref);
      } catch (e, stackTrace) {
        exceptions.add((step, e, stackTrace));
      }
    }

    await _reportInitExceptions(exceptions);

    return _initializationCompleter.complete();
  }

  Future<void> _reportInitExceptions(
    List<(Initializer, Object, StackTrace)> exceptions,
  ) async {
    await exceptions.map(
      (exception) async {
        final (step, e, stackTrace) = exception;

        await _ref
            .read(loggingServiceProvider)
            .warning(
              LogRecord(
                message: 'Initialization step failed',
                moduleName: '$InitializationService',
                data: {'step': step.runtimeType.toString()},
                error: e,
                stackTrace: stackTrace,
              ),
            );
      },
    ).wait;
  }
}
