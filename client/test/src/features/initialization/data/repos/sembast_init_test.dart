import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/kv_database.dart';
import 'package:church_admin/src/features/initialization/data/repos/sembast_init.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_logging_service.dart';

void main() {
  late FakeLoggingService logging;

  setUp(() => logging = FakeLoggingService());

  tearDown(resetGlobalProviderContainer);

  test(
    'a local database that fails to open is reported with the stack',
    () async {
      final corrupted = Exception('corrupted database file');
      globalProviderContainer = ProviderContainer(
        overrides: [
          loggingServiceProvider.overrideWithValue(logging),
          sembastProvider.overrideWith((ref, database) => throw corrupted),
        ],
        retry: (_, _) => null,
      );

      await globalProviderContainer.read(
        Provider((ref) => const SembastInit().initialize(ref)),
      );

      expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', corrupted)
            .having((r) => r.stackTrace, 'stackTrace', isNotNull),
      );
    },
  );
}
