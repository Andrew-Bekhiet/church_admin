import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('CoreSessionGate', () {
    const childKey = ValueKey((CoreSessionGate, #child));
    const networkFailure = CoreNetworkException(message: 'Offline');
    final readyTokens = CoreSessionTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      expiresAt: DateTime.utc(2026, 12, 7, 12),
      accountId: 'account-1',
      firebaseUid: 'uid-servant-a',
    );

    late MockCoreSessionManager sessionManager;
    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late CoreSessionCubit sessionCubit;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;

    setUp(() {
      sessionManager = MockCoreSessionManager();
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      when(
        () => sessionManager.sessionLost,
      ).thenAnswer((_) => const Stream.empty());
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) async => null);
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(() => supervisionApi.getCohorts()).thenAnswer((_) async => const []);

      sessionCubit = CoreSessionCubit(
        sessionManager: sessionManager,
        connectivity: const Stream.empty(),
      );
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => CoreUserRole.none,
      );
      initGlobalProviderContainer([
        coreSessionCubitProvider.overrideWithValue(sessionCubit),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(
          bootstrapCubit,
        ),
      ]);
    });

    tearDown(() async {
      await sessionCubit.close();
      await bootstrapCubit.close();
      resetGlobalProviderContainer();
    });

    testWidgets('shows a loading indicator while the session loads', (
      tester,
    ) async {
      final restore = Completer<CoreSessionTokens?>();
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) => restore.future);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );

      expect(find.byKey(CoreSessionGateKeys.loading), findsOneWidget);
      expect(find.byKey(childKey), findsNothing);
    });

    testWidgets('holds the place of a page that gives its shape while the '
        'session loads', (tester) async {
      final restore = Completer<CoreSessionTokens?>();
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) => restore.future);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(
          loadingShape: NotebookSkeletonShape.cards,
          child: SizedBox(key: childKey),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(CoreSessionGateKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tells a user the Core has not synced that his account is '
        'being prepared', (tester) async {
      when(() => sessionManager.exchange()).thenThrow(
        const CoreUserNotProvisionedException(message: 'Not synced'),
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pump();

      expect(find.byKey(CoreSessionGateKeys.notProvisioned), findsOneWidget);
      expect(find.byKey(childKey), findsNothing);
    });

    testWidgets('retrying after the Core was unreachable opens the notebook', (
      tester,
    ) async {
      when(() => sessionManager.exchange()).thenThrow(networkFailure);
      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pump();
      expect(find.byKey(CoreSessionGateKeys.unavailable), findsOneWidget);
      when(
        () => sessionManager.exchange(forceRefresh: true),
      ).thenAnswer((_) async => readyTokens);

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('coming back to the app after the Core was unreachable opens '
        'the notebook', (tester) async {
      when(() => sessionManager.exchange()).thenThrow(networkFailure);
      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pump();
      expect(find.byKey(CoreSessionGateKeys.unavailable), findsOneWidget);
      when(() => sessionManager.exchange())
          .thenAnswer((_) async => readyTokens);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('shows the signed-out view when the exchange is refused', (
      tester,
    ) async {
      when(() => sessionManager.exchange()).thenThrow(
        const CoreUnauthenticatedException(message: 'Account disabled'),
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pump();

      expect(find.byKey(CoreSessionGateKeys.signedOut), findsOneWidget);
      expect(find.byKey(childKey), findsNothing);
    });

    testWidgets('a ready session shows the notebook and loads its profile', (
      tester,
    ) async {
      when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => readyTokens);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(childKey), findsOneWidget);
      expect(bootstrapCubit.state, isA<SpiritualNotebookBootstrapLoaded>());
    });

    testWidgets('with reduced motion the notebook replaces the loader in one '
        'frame', (tester) async {
      final restore = Completer<CoreSessionTokens?>();
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) => restore.future);
      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
        disableAnimations: true,
      );

      restore.complete(readyTokens);
      await tester.pump();

      expect(find.byKey(CoreSessionGateKeys.ready), findsOneWidget);
      expect(find.byKey(CoreSessionGateKeys.loading), findsNothing);
    });

    testWidgets('a titled gate shows its title while the session loads', (
      tester,
    ) async {
      const title = 'نوتتي';
      final restore = Completer<CoreSessionTokens?>();
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) => restore.future);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(
          title: title,
          child: SizedBox(key: childKey),
        ),
      );

      expect(find.byKey(CoreSessionGateKeys.loading), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(CoreSessionGateKeys.title)).data,
        title,
      );
    });

    testWidgets('a titled gate leaves the page to its child once ready', (
      tester,
    ) async {
      when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => readyTokens);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(
          title: 'نوتتي',
          child: SizedBox(key: childKey),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(childKey), findsOneWidget);
      expect(find.byKey(CoreSessionGateKeys.title), findsNothing);
    });

    for (final route in const <AppRoute>[
      ServantNotebookRoute(),
      ServantAccountRoute(),
      ServantOwnMedalsRoute(profileId: 'profile-1'),
      ServantOwnRuleRoute(profileId: 'profile-1', displayName: 'مينا'),
    ]) {
      testWidgets('${route.path} opens behind the session gate', (
        tester,
      ) async {
        final restore = Completer<CoreSessionTokens?>();
        when(() => sessionManager.restoreOrEndStoredSession())
            .thenAnswer((_) => restore.future);

        await SpiritualNotebookTestApp.pump(
          tester,
          Builder(builder: route.build),
        );

        expect(find.byKey(CoreSessionGateKeys.loading), findsOneWidget);
      });
    }

    testWidgets('a quiet gate shows nothing while the session loads', (
      tester,
    ) async {
      final restore = Completer<CoreSessionTokens?>();
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) => restore.future);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate.quiet(child: SizedBox(key: childKey)),
      );

      expect(find.byKey(CoreSessionGateKeys.quiet), findsOneWidget);
      expect(find.byKey(CoreSessionGateKeys.loading), findsNothing);
    });

    testWidgets('a quiet gate shows no error, and no retry, when the Core is '
        'out of reach', (tester) async {
      when(() => sessionManager.exchange()).thenThrow(networkFailure);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate.quiet(child: SizedBox(key: childKey)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(CoreSessionGateKeys.quiet), findsOneWidget);
      expect(find.byKey(CoreSessionGateKeys.unavailable), findsNothing);
      expect(find.byKey(CoreStatusViewKeys.action), findsNothing);
    });

    testWidgets('a quiet gate shows its child and loads the profile once the '
        'session is ready', (tester) async {
      when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => readyTokens);

      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate.quiet(child: SizedBox(key: childKey)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(childKey), findsOneWidget);
      expect(bootstrapCubit.state, isA<SpiritualNotebookBootstrapLoaded>());
    });
  });

  group('CoreSessionGate without a connection', () {
    const childKey = ValueKey((CoreSessionGate, #child));

    late bool online;
    late CoreSessionManager sessionManager;
    late CoreSessionCubit sessionCubit;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      online = false;
      final server = FakeCoreServer()
        ..reply('/v1/auth/exchange', [
          const FakeCoreReply(200, {
            'access_token': 'access-exchanged',
            'refresh_token': 'refresh-exchanged',
            'expires_in': 900,
            'account_id': 'account-1',
          }),
        ]);
      sessionManager = server.sessionManager(
        fetchIdToken: ({required forceRefresh}) async {
          if (!online) {
            throw FirebaseAuthException(code: 'network-request-failed');
          }

          return 'firebase-id';
        },
        currentFirebaseUid: () => 'uid-servant-a',
      );
      final notebookApi = MockCoreNotebookApi();
      final supervisionApi = MockCoreSupervisionApi();
      when(notebookApi.getProfiles).thenAnswer((_) async => const []);
      when(supervisionApi.getCohorts).thenAnswer((_) async => const []);

      sessionCubit = CoreSessionCubit(
        sessionManager: sessionManager,
        connectivity: const Stream.empty(),
      );
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => CoreUserRole.none,
      );
      initGlobalProviderContainer([
        coreSessionCubitProvider.overrideWithValue(sessionCubit),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(
          bootstrapCubit,
        ),
      ]);
    });

    tearDown(() async {
      await sessionCubit.close();
      await bootstrapCubit.close();
      sessionManager.dispose();
      resetGlobalProviderContainer();
    });

    testWidgets('retrying while still offline offers the retry again', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(find.byKey(CoreStatusViewKeys.action), findsOneWidget);
    });

    testWidgets('retrying once back online opens the notebook', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );
      await tester.pumpAndSettle();
      online = true;

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(find.byKey(childKey), findsOneWidget);
    });
  });
}
