import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';

extension LogWarningInsteadOfThrowing on Future<void> {
  Future<void> logWarningInsteadOfThrowing() async {
    try {
      await this;
    } catch (error, stackTrace) {
      _warnWithoutWaiting(LogRecord(error: error, stackTrace: stackTrace));
    }
  }

  void _warnWithoutWaiting(LogRecord record) {
    Future.sync(() => LoggingService.I.warning(record)).ignore();
  }
}
