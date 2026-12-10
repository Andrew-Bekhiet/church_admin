import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fake_core_server.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('CoreSessionCubit with the Core', () {
    const servantUid = 'uid-servant-a';
    const exchangePath = '/v1/auth/exchange';
    const exchangedBody = {
      'access_token': 'access-exchanged',
      'refresh_token': 'refresh-exchanged',
      'expires_in': 900,
      'account_id': 'account-1',
    };
    const networkFailure = CoreNetworkException(message: 'Offline');

    late FakeCoreServer server;
    late Object? idTokenFailure;
    late CoreSessionManager sessionManager;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      server = FakeCoreServer()
        ..reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);
      idTokenFailure = null;
      sessionManager = server.sessionManager(
        fetchIdToken: ({required forceRefresh}) async {
          if (idTokenFailure case final failure?) throw failure;

          return 'firebase-id';
        },
        currentFirebaseUid: () => servantUid,
      );
    });

    tearDown(() => sessionManager.dispose());

    CoreSessionCubit buildCubit() => CoreSessionCubit(
      sessionManager: sessionManager,
      notebookApi: MockCoreNotebookApi(),
      offlineMarkQueue: OfflineMarkQueue(),
      connectivity: const Stream.empty(),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'retrying while Firebase cannot fetch an ID token offers the retry again',
      setUp: () => idTokenFailure = FirebaseAuthException(
        code: 'network-request-failed',
      ),
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (cubit) => cubit.retry(),
      expect: () => [
        const CoreSessionLoading(),
        isA<CoreSessionUnavailable>(),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a double tap on retry starts one Core session',
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (cubit) => Future.wait([
        cubit.retry(),
        cubit.retry(),
      ]),
      verify: (_) => expect(server.requestsTo(exchangePath), hasLength(1)),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'an exchange answer the app cannot read offers the retry instead of '
      'loading forever',
      setUp: () {
        final unreadableBody = {...exchangedBody}..['expires_in'] = 'soon';
        server.reply(exchangePath, [FakeCoreReply(200, unreadableBody)]);
      },
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        isA<CoreSessionUnavailable>(),
      ],
    );
  });
}
