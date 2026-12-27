import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';

extension LogWarningInsteadOfThrowing on Future<void> {
  Future<void> logWarningInsteadOfThrowing(
    LoggingService loggingService,
  ) async {
    try {
      await this;
    } catch (error, stackTrace) {
      Future.sync(
        () => loggingService.warning(
          LogRecord(error: error, stackTrace: stackTrace),
        ),
      ).ignore();
    }
  }
}
