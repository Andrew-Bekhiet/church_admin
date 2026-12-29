import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_logging_service.dart';
import '../support/fake_core_server.dart';

class FakeUserChangesAuthRepository extends Fake implements AuthRepository {
  @override
  final Stream<AuthUser?> userChanges;

  FakeUserChangesAuthRepository({required this.userChanges});
}

class MockCoreSessionStorage extends Mock implements CoreSessionStorage {}

class MockFirebaseAuth extends Mock implements firebase_auth.FirebaseAuth {}

class MockFirebaseUser extends Mock implements firebase_auth.User {}

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('Signing out of Church Admin', () {
    const servant = AuthUser(
      uid: 'uid-servant-a',
      email: 'servant@example.test',
      emailVerified: true,
      idToken: 'firebase-id',
    );
    final storedTokens = CoreSessionTokens(
      accessToken: 'access-active',
      refreshToken: 'refresh-active',
      expiresAt: DateTime.utc(2099),
      accountId: 'account-1',
      firebaseUid: servant.uid,
    );
    final queuedMark = QueuedMark(
      opId: 'op-1',
      profileId: 'profile-1',
      day: '2026-12-01',
      item: 'prayer_prime',
      value: 1,
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );

    late StreamController<AuthUser?> userChanges;
    late FakeLoggingService loggingService;
    late FakeCoreServer server;
    late ProviderContainer container;

    void signInAndOutKeepingSessionIn(CoreSessionStorage storage) {
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeUserChangesAuthRepository(userChanges: userChanges.stream),
          ),
          loggingServiceProvider.overrideWithValue(loggingService),
          coreSessionManagerProvider.overrideWithValue(
            server.sessionManager(
              storage: storage,
              fetchIdToken: ({required forceRefresh}) async => null,
              currentFirebaseUid: () => null,
            ),
          ),
        ],
      )..read(userDataWiperProvider);

      userChanges
        ..add(servant)
        ..add(null);
    }

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      userChanges = StreamController.broadcast();
      loggingService = FakeLoggingService();
      server = FakeCoreServer()
        ..reply('/v1/auth/sign-out', [const FakeCoreReply(204)]);
    });

    tearDown(() async {
      container.dispose();
      await userChanges.close();
    });

    test(
      'deletes the Core session even when the notebook was never opened',
      () async {
        final storage = CoreSessionStorage(
          storage: const FlutterSecureStorage(),
        );
        await storage.write(storedTokens);

        signInAndOutKeepingSessionIn(storage);
        await pumpEventQueue();

        expect(await storage.read(), isNull);
      },
    );

    test(
      'a Core session the device cannot delete is reported to the log',
      () async {
        final storage = MockCoreSessionStorage();
        when(storage.read).thenAnswer((_) async => storedTokens);
        when(storage.clear).thenAnswer(
          (_) async => throw PlatformException(code: 'KEYSTORE_LOCKED'),
        );

        signInAndOutKeepingSessionIn(storage);
        await pumpEventQueue();

        expect(loggingService.reportedExceptions, [
          isA<LogRecord>().having(
            (record) => record.error,
            'error',
            isA<CoreApiException>(),
          ),
        ]);
      },
    );

    test(
      'discards the marks queued offline, which the next user cannot send',
      () async {
        await OfflineMarkQueue().enqueue(queuedMark);

        signInAndOutKeepingSessionIn(
          CoreSessionStorage(storage: const FlutterSecureStorage()),
        );
        await pumpEventQueue();

        expect(await OfflineMarkQueue().readAll(), isEmpty);
      },
    );

    test('leaves no answer he had begun on the phone', () async {
      const id = AnswerDraftId(
        profileId: 'profile-1',
        day: '2026-12-10',
        itemKey: 'q_1',
      );
      await AnswerDraftStore(loggingService: LoggingService.I).write(
        id,
        const StoredAnswerDraft(
          draft: AnswerDraft(text: 'كلام خاص'),
          seen: SeenQuestion(text: '', visibility: AnswerVisibility.private),
        ),
      );
      final storage = MockCoreSessionStorage();
      when(storage.read).thenAnswer((_) async => storedTokens);
      when(storage.clear).thenAnswer((_) async {});

      signInAndOutKeepingSessionIn(storage);
      await pumpEventQueue();

      expect(
        await AnswerDraftStore(loggingService: LoggingService.I).read(id),
        isNull,
      );
    });

    test('from any screen sends the marks queued offline to the Core while '
        'the user is still signed in', () async {
      final firebaseAuth = MockFirebaseAuth();
      final notebookApi = MockCoreNotebookApi();
      bool isSignedIn = true;
      bool? signedInWhenTheCoreGotTheMark;
      when(
        () => firebaseAuth.currentUser,
      ).thenAnswer((_) => isSignedIn ? MockFirebaseUser() : null);
      when(firebaseAuth.signOut).thenAnswer((_) async => isSignedIn = false);
      when(() => notebookApi.sendQueuedMark(queuedMark)).thenAnswer((_) async {
        signedInWhenTheCoreGotTheMark = isSignedIn;

        return DayView.fromJson(const {});
      });
      container = ProviderContainer(
        overrides: [
          firebaseAuthProvider.overrideWithValue(firebaseAuth),
          coreNotebookApiProvider.overrideWithValue(notebookApi),
          loggingServiceProvider.overrideWithValue(loggingService),
        ],
      );
      await container.read(offlineMarkQueueProvider).enqueue(queuedMark);

      // The sign-out button, the lock screen, an account deletion and a
      // revoked session all sign out through the auth repository.
      await container.read(authRepositoryProvider).signOut();

      expect(signedInWhenTheCoreGotTheMark, isTrue);
    });
  });
}
