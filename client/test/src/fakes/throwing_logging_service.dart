import 'package:church_admin/src/core/logging/domain/models/log_record.dart';

import 'fake_logging_service.dart';

class ThrowingLoggingService extends FakeLoggingService {
  final Object failure;

  ThrowingLoggingService(this.failure);

  @override
  Future<void> exception(LogRecord record) async => throw failure;
}
