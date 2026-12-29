import 'package:church_admin/src/core/logging/domain/models/logging_settings.dart';

abstract interface class LoggingSettingsStore {
  Future<LoggingSettings> read();

  Future<void> write(LoggingSettings settings);
}
