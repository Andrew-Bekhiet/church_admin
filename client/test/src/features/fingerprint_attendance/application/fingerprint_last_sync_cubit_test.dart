import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_sync_status_dao.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_last_sync_cubit.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_last_sync_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';

class _MockFingerprintSyncStatusDAO extends Mock
    implements FingerprintSyncStatusDAO {}

void main() {
  group('FingerprintLastSyncCubit', () {
    late _MockFingerprintSyncStatusDAO dao;
    late StreamController<DateTime?> serverLastSyncedAt;
    late FakeLoggingService logging;
    final offline = StateError('offline');
    final offlineStack = StackTrace.current;

    FingerprintLastSyncCubit cubit() => FingerprintLastSyncCubit(
      fingerprintSyncStatus: dao,
      loggingService: logging,
    );

    setUp(() {
      dao = _MockFingerprintSyncStatusDAO();
      logging = FakeLoggingService();
      serverLastSyncedAt = StreamController();
      addTearDown(serverLastSyncedAt.close);
      when(
        dao.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => serverLastSyncedAt.stream);
    });

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'is loading until the server answers',
      build: cubit,
      verify: (cubit) =>
          expect(cubit.state, const FingerprintLastSyncLoading()),
    );

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'reports never synced when the server holds no sync status',
      build: cubit,
      act: (_) => serverLastSyncedAt.add(null),
      expect: () => [const FingerprintLastSyncNever()],
    );

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'reports the time the server last synced at',
      build: cubit,
      act: (_) => serverLastSyncedAt.add(DateTime.utc(2026, 11, 20, 7, 5)),
      expect: () => [
        FingerprintLastSyncKnown(DateTime.utc(2026, 11, 20, 7, 5)),
      ],
    );

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'reports the sync status as unavailable when reading it fails',
      build: cubit,
      act: (_) => serverLastSyncedAt.addError(StateError('offline')),
      expect: () => [isA<FingerprintLastSyncUnavailable>()],
    );

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'a failed sync status read sends its error and stack to logging',
      build: cubit,
      act: (_) => serverLastSyncedAt.addError(offline, offlineStack),
      verify: (_) => expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', offline)
            .having((r) => r.stackTrace, 'stackTrace', same(offlineStack)),
      ),
    );

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'moves from never synced to the time once the server reports one',
      build: cubit,
      act: (_) {
        serverLastSyncedAt
          ..add(null)
          ..add(DateTime.utc(2026, 11, 20, 7, 5));
      },
      expect: () => [
        const FingerprintLastSyncNever(),
        FingerprintLastSyncKnown(DateTime.utc(2026, 11, 20, 7, 5)),
      ],
    );

    blocTest<FingerprintLastSyncCubit, FingerprintLastSyncState>(
      'stops listening to the server when closed',
      build: cubit,
      act: (cubit) => cubit.close(),
      verify: (_) => expect(serverLastSyncedAt.hasListener, isFalse),
    );
  });
}
