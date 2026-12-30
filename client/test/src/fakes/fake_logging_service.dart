import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeLoggingService extends Fake implements LoggingService {
  final List<LogRecord> reportedErrors = [];
  final List<LogRecord> reportedExceptions = [];
  final List<LogRecord> configRecords = [];

  @override
  Future<void> exception(LogRecord record) async =>
      reportedExceptions.add(record);

  @override
  Future<void> config(LogRecord record) async => configRecords.add(record);

  @override
  Future<void> warning(LogRecord record) async {}

  @override
  Future<void> error(LogRecord record) async => reportedErrors.add(record);

  @override
  Future<void> showErrorDialogAndReport(
    BuildContext context,
    LogRecord record,
  ) async {
    showDialog<void>(
      context: context,
      builder: (context) => CAErrorDialog(exception: record.error ?? record),
    );
    await error(record);
  }
}
