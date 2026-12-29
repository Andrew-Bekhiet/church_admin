import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_user.dart';

import 'fake_logging_service.dart';

class RecordingLoggingService extends FakeLoggingService {
  final List<LoggingUser?> identifiedUsers = [];

  @override
  Future<void> identify(LoggingUser? user) async => identifiedUsers.add(user);

  @override
  Future<void> info(LogRecord record) async {}

  @override
  Future<void> config(LogRecord record) async {}
}
