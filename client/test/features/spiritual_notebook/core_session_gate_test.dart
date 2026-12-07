import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/pump_spiritual_notebook.dart';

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
      when(() => sessionManager.restore()).thenAnswer((_) async => null);
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(() => supervisionApi.getCohorts()).thenAnswer((_) async => const []);

      sessionCubit = CoreSessionCubit(
        sessionManager: sessionManager,
        notebookApi: notebookApi,
        offlineMarkQueue: OfflineMarkQueue(),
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
      when(() => sessionManager.restore()).thenAnswer((_) => restore.future);

      await pumpSpiritualNotebookApp(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );

      expect(find.byKey(CoreSessionGateKeys.loading), findsOneWidget);
      expect(find.byKey(childKey), findsNothing);
    });

    testWidgets('tells a user the Core has not synced that his account is '
        'being prepared', (tester) async {
      when(() => sessionManager.exchange()).thenThrow(
        const CoreUserNotProvisionedException(message: 'Not synced'),
      );

      await pumpSpiritualNotebookApp(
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
      await pumpSpiritualNotebookApp(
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

    testWidgets('shows the signed-out view when the exchange is refused', (
      tester,
    ) async {
      when(() => sessionManager.exchange()).thenThrow(
        const CoreUnauthenticatedException(message: 'Account disabled'),
      );

      await pumpSpiritualNotebookApp(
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
        () => sessionManager.restore(),
      ).thenAnswer((_) async => readyTokens);

      await pumpSpiritualNotebookApp(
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
      when(() => sessionManager.restore()).thenAnswer((_) => restore.future);
      await pumpSpiritualNotebookApp(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
        disableAnimations: true,
      );

      restore.complete(readyTokens);
      await tester.pump();

      expect(find.byKey(CoreSessionGateKeys.ready), findsOneWidget);
      expect(find.byKey(CoreSessionGateKeys.loading), findsNothing);
    });
  });
}
