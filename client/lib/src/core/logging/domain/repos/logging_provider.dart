import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_level.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_settings.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_user.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:flutter/widgets.dart';

abstract interface class LoggingProvider {
  List<NavigatorObserver> get navigatorObservers;

  bool isEnabledBy(LoggingSettings settings);

  Future<void> initialize(LoggingSettings settings);

  Future<void> identify(LoggingUser? user);

  Future<void> setGlobalContext(Json contexts);

  Future<void> setGlobalTags(Map<String, String> tags);

  Future<void> recordStep(LoggingLevel level, String message, Json? data);

  Future<void> captureException(LogRecord record, Json contexts);

  Future<void> log(LoggingLevel level, String message, Json? attributes);
}
