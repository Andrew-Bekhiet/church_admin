import 'dart:async';

import 'package:church_admin/src/core/logging/application/dio_logging_interceptor.dart';
import 'package:church_admin/src/core/logging/application/logging_link.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_level.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_user.dart';
import 'package:church_admin/src/core/logging/domain/repos/logging_provider.dart';
import 'package:church_admin/src/core/logging/domain/repos/logging_settings_store.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/core/widgets/ca_error_widget.dart';
import 'package:dio/dio.dart';
import 'package:graphql/client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class LoggingService {
  static LoggingService get I =>
      globalProviderContainer.read(loggingServiceProvider);

  final List<LoggingProvider> providers;

  final LoggingSettingsStore _settingsStore;

  List<LoggingProvider> _enabledProviders = [];

  StreamSubscription<void>? _featureFlagsSubscription;

  void Function(FlutterErrorDetails details)? _previousOnError;

  late final Interceptor dioInterceptor = DioLoggingInterceptor(this);

  late final Link loggingLink = LoggingLink(this);

  List<NavigatorObserver> get navigatorObservers => _enabledProviders
      .expand((provider) => provider.navigatorObservers)
      .toList();

  LoggingService(this.providers, this._settingsStore);

  void _onFlutterError(FlutterErrorDetails details) {
    final message = details.exceptionAsString();

    unawaited(
      _forEachEnabledProvider(
        (provider) => provider.recordStep(LoggingLevel.error, message, null),
      ),
    );

    _previousOnError?.call(details);
  }

  Future<void> initialize() async {
    final settings = await _settingsStore.read();

    _enabledProviders = providers
        .where((provider) => provider.isEnabledBy(settings))
        .toList();

    await _forEachEnabledProvider(
      (provider) => provider.initialize(settings),
    );

    _previousOnError = FlutterError.onError;
    FlutterError.onError = _onFlutterError;
    ErrorWidget.builder = (details) => CAErrorWidget(details: details);

    await _tagShorebirdPatch();
  }

  Future<void> _tagShorebirdPatch() async {
    try {
      final patch = await ShorebirdUpdater().readCurrentPatch();

      if (patch case final Patch patch) {
        await setGlobalTags({'shorebirdPatchNumber': '${patch.number}'});
      }
    } catch (_) {
      return;
    }
  }

  Future<void> startSyncingWithFeatureFlags({
    required FeatureFlagsRepository featureFlags,
    required Json Function() readUserPreferences,
  }) async {
    await _syncWithFeatureFlags(featureFlags, readUserPreferences);

    _featureFlagsSubscription = featureFlags.onConfigChanged.listen(
      (_) =>
          unawaited(_syncWithFeatureFlags(featureFlags, readUserPreferences)),
    );
  }

  Future<void> _syncWithFeatureFlags(
    FeatureFlagsRepository featureFlags,
    Json Function() readUserPreferences,
  ) async {
    await _settingsStore.write(featureFlags.loggingSettings);
    await _forEachEnabledProvider(
      (provider) => provider.setGlobalContext(
        {
          'Feature Flags': featureFlags.toJson(),
          'UserPreferences': readUserPreferences(),
        },
      ),
    );
  }

  Future<void> setGlobalTags(Map<String, String> tags) async {
    await _forEachEnabledProvider(
      (provider) => provider.setGlobalTags(tags),
    );
  }

  Future<void> identify(LoggingUser? user) async {
    await _forEachEnabledProvider((provider) => provider.identify(user));
  }

  Future<void> log(LoggingLevel level, LogRecord record) async {
    final message = _formatRecordMessage(record);

    if (message.isNotEmpty) {
      await _forEachEnabledProviderPrintingFailures(
        (provider) => provider.recordStep(level, message, record.data),
      );
    }

    if (level >= LoggingLevel.exception || record.error != null) {
      final contexts = {
        ...?record.data,
        'moduleName': record.moduleName,
        'eventName': record.eventName,
      };

      await _forEachEnabledProviderPrintingFailures(
        (provider) => provider.captureException(record, contexts),
      );
    }

    await _forEachEnabledProviderPrintingFailures(
      (provider) => provider.log(level, message, record.data),
    );
  }

  Future<void> _forEachEnabledProvider(
    Future<void> Function(LoggingProvider provider) action,
  ) => Future.wait(_enabledProviders.map(action));

  Future<void> _forEachEnabledProviderPrintingFailures(
    Future<void> Function(LoggingProvider provider) action,
  ) => _forEachEnabledProvider((provider) async {
    try {
      await action(provider);
    } catch (error) {
      debugPrint('${provider.runtimeType} failed to log: $error');
    }
  });

  String _formatRecordMessage(LogRecord record) {
    final msgBuilder = StringBuffer();

    if (record.moduleName case final moduleName?) {
      msgBuilder.write('[$moduleName]');
      if (record.eventName != null || record.message != null) {
        msgBuilder.write(': ');
      }
    }

    if (record.eventName case final eventName?) {
      msgBuilder.write(eventName);
      if (record.message != null) {
        msgBuilder.write(': ');
      }
    }

    if (record.message case final message?) {
      msgBuilder.write(message);
    }

    return msgBuilder.toString();
  }

  Future<void> fine(LogRecord record) async {
    await log(LoggingLevel.fine, record);
  }

  Future<void> config(LogRecord record) async {
    await log(LoggingLevel.config, record);
  }

  Future<void> info(LogRecord record) async {
    await log(LoggingLevel.info, record);
  }

  Future<void> warning(LogRecord record) async {
    await log(LoggingLevel.warning, record);
  }

  Future<void> exception(LogRecord record) async {
    await log(LoggingLevel.exception, record);
  }

  Future<void> error(LogRecord record) async {
    await log(LoggingLevel.error, record);
  }

  Future<void> showErrorDialogAndReport(
    BuildContext context,
    LogRecord record,
  ) async {
    showDialog<void>(
      context: context,
      builder: (_) => CAErrorDialog(
        exception: record.error ?? _formatRecordMessage(record),
      ),
    );

    await error(record);
  }

  Future<void> dispose() async {
    await _featureFlagsSubscription?.cancel();
    _featureFlagsSubscription = null;

    if (FlutterError.onError == _onFlutterError) {
      FlutterError.onError = _previousOnError;
    }
  }
}
