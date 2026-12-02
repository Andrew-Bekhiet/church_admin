import 'package:church_admin/church_admin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_logging_service.dart';

void main() {
  late FakeLoggingService logging;
  final corrupted = Exception('corrupted database file');

  setUp(() {
    logging = FakeLoggingService();
    globalProviderContainer = ProviderContainer(
      overrides: [
        loggingServiceProvider.overrideWithValue(logging),
        sembastProvider.overrideWith((ref, database) => throw corrupted),
      ],
      retry: (_, _) => null,
    );
  });

  tearDown(resetGlobalProviderContainer);

  test(
    'a local database that fails to open is reported with the stack',
    () async {
      await const SembastInit().initialize();

      expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', corrupted)
            .having((r) => r.stackTrace, 'stackTrace', isNotNull),
      );
    },
  );
}
