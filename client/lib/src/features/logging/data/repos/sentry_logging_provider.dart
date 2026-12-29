import 'dart:async';

import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_level.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_settings.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_user.dart';
import 'package:church_admin/src/core/logging/domain/repos/logging_provider.dart';
import 'package:church_admin/src/core/services/secrets/secrets_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class SentryLoggingProvider implements LoggingProvider {
  final SecretsService _secretsService;

  @override
  late final List<NavigatorObserver> navigatorObservers = [
    SentryNavigatorObserver(),
  ];

  SentryLoggingProvider({required this._secretsService});

  @override
  bool isEnabledBy(LoggingSettings settings) => settings.enableSentry;

  @override
  Future<void> initialize(LoggingSettings settings) async {
    await SentryFlutter.init(
      (options) => options
        ..dsn = _secretsService.sentryDSN
        ..environment = kReleaseMode ? 'release' : 'debug'
        ..enableAutoPerformanceTracing = true
        ..sendDefaultPii = true
        ..enableTimeToFullDisplayTracing = true
        ..anrEnabled = true
        ..debug = false
        ..enableNativeCrashHandling = true
        ..enableDeduplication = true
        ..attachThreads = true
        ..enableWindowMetricBreadcrumbs = true
        ..reportSilentFlutterErrors = true
        ..attachScreenshot = true
        ..screenshotQuality = SentryScreenshotQuality.low
        ..enableUserInteractionTracing = true
        ..replay.sessionSampleRate = settings.sessionReplaySampleRate
        ..replay.onErrorSampleRate = 1
        ..privacy.maskAllText = true
        ..privacy.maskAllImages = true,
    );
  }

  @override
  Future<void> identify(LoggingUser? user) async {
    await Sentry.configureScope(
      (scope) => scope.setUser(
        switch (user) {
          null => null,
          final user => SentryUser(
            id: user.firebaseUid,
            email: user.email,
            name: user.name,
            data: {...user.properties, 'hasuraUserId': user.id},
          ),
        },
      ),
    );
  }

  Future<void> _setContexts(Scope scope, Json contexts) async {
    await Future.wait(
      contexts.entries.map((e) async => scope.setContexts(e.key, e.value)),
    );
  }

  @override
  Future<void> setGlobalContext(Json contexts) async {
    await Sentry.configureScope((scope) => _setContexts(scope, contexts));
  }

  @override
  Future<void> setGlobalTags(Map<String, String> tags) async {
    await Sentry.configureScope(
      (scope) async => Future.wait(
        tags.entries.map((e) async => scope.setTag(e.key, e.value)),
      ),
    );
  }

  @override
  Future<void> recordStep(
    LoggingLevel level,
    String message,
    Json? data,
  ) async {
    await Sentry.addBreadcrumb(
      Breadcrumb(level: level._sentryLevel, message: message, data: data),
    );
  }

  @override
  Future<void> captureException(LogRecord record, Json contexts) async {
    await Sentry.captureException(
      record.error,
      stackTrace: record.stackTrace,
      hint: Hint.withMap({'data': record.data}),
      withScope: (scope) => _setContexts(scope, contexts),
    );
  }

  @override
  Future<void> log(
    LoggingLevel level,
    String message,
    Json? attributes,
  ) async {
    final logFn = switch (level) {
      LoggingLevel.error => Sentry.logger.fatal,
      LoggingLevel.exception => Sentry.logger.error,
      LoggingLevel.warning => Sentry.logger.warn,
      LoggingLevel.info => Sentry.logger.info,
      LoggingLevel.fine || LoggingLevel.config => Sentry.logger.debug,
    };

    logFn(
      message,
      attributes: attributes?.map(
        (key, value) => MapEntry(
          key,
          switch (value) {
            final bool v => SentryAttribute.bool(v),
            final int v => SentryAttribute.int(v),
            final double v => SentryAttribute.double(v),
            final String v => SentryAttribute.string(v),
            final Object? v => SentryAttribute.string(v.toString()),
          },
        ),
      ),
    );
  }
}

extension on LoggingLevel {
  SentryLevel get _sentryLevel => switch (this) {
    LoggingLevel.fine || LoggingLevel.config => SentryLevel.debug,
    LoggingLevel.info => SentryLevel.info,
    LoggingLevel.warning => SentryLevel.warning,
    LoggingLevel.exception => SentryLevel.error,
    LoggingLevel.error => SentryLevel.fatal,
  };
}
