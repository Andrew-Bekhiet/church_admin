import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/attendance_export_request.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../utils.dart';

class MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class MockHttpsCallable extends Mock implements HttpsCallable {}

void main() {
  late ProviderContainer container;
  late MockHttpsCallable tryClaimAccountCallable;
  late MockHttpsCallable exportAttendanceCallable;
  late FunctionsService unit;

  setUp(() {
    tryClaimAccountCallable = MockHttpsCallable();
    final functions = MockFirebaseFunctions();
    when(
      () => functions.httpsCallable('tryClaimAccount'),
    ).thenReturn(tryClaimAccountCallable);
    exportAttendanceCallable = MockHttpsCallable();
    when(
      () => functions.httpsCallable(
        'exportAttendance',
        options: any(named: 'options'),
      ),
    ).thenReturn(exportAttendanceCallable);

    container = initGlobalProviderContainer([
      firebaseFunctionsProvider.overrideWithValue(functions),
    ]);
    unit = FunctionsService(
      dio: Dio(),
      secretsService: container.read(secretsServiceProvider),
      firebaseFunctions: container.read(
        firebaseFunctionsProvider,
      ),
    );
  });

  tearDown(defaultTearDown);

  group('tryClaimAccount', () {
    test('a claim the server accepts reports the account as claimed', () async {
      when(
        () => tryClaimAccountCallable.call<void>(),
      ).thenAnswer((_) async => MockHttpsCallableResult());

      expect(await unit.tryClaimAccount(), isTrue);
    });

    for (final code in ['unauthenticated', 'not-found', 'aborted']) {
      test('a claim answered with $code reports nothing to claim', () async {
        when(
          () => tryClaimAccountCallable.call<void>(),
        ).thenThrow(FirebaseFunctionsException(code: code, message: code));

        expect(await unit.tryClaimAccount(), isFalse);
      });
    }

    test('a claim failing for any other reason is rethrown', () async {
      when(() => tryClaimAccountCallable.call<void>()).thenThrow(
        FirebaseFunctionsException(code: 'unavailable', message: 'offline'),
      );

      await expectLater(
        unit.tryClaimAccount(),
        throwsA(
          isA<FirebaseFunctionsException>().having(
            (e) => e.code,
            'code',
            'unavailable',
          ),
        ),
      );
    });
  });

  group('exportAttendance', () {
    test('asks for the chosen days, people and filters and returns the '
        "file's link", () async {
      const downloadUrl = 'https://example.com/attendance.xlsx';
      final result = MockExportResult();
      when(() => result.data).thenReturn({'downloadUrl': downloadUrl});
      when(
        () => exportAttendanceCallable.call<Object?>(any()),
      ).thenAnswer((_) async => result);

      final url = await unit.exportAttendance(
        AttendanceExportRequest(
          meetingId: 'meeting',
          audience: 'onlyPersons',
          firstDay: DateTime(2026, 10),
          lastDay: DateTime(2026, 10, 24),
          studyYears: const {4, 5},
          isMale: false,
        ),
      );

      expect(url, downloadUrl);
      verify(
        () => exportAttendanceCallable.call<Object?>({
          'meetingId': 'meeting',
          'audience': 'onlyPersons',
          'dayFrom': '2026-10-01',
          'dayTo': '2026-10-24',
          'studyYears': [4, 5],
          'isMale': false,
        }),
      );
    });
  });
}

class MockHttpsCallableResult extends Mock
    implements HttpsCallableResult<void> {}

class MockExportResult extends Mock implements HttpsCallableResult<Object?> {}
