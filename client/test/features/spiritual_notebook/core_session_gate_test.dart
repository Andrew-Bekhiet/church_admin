import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/pump_spiritual_notebook.dart';

class _MockCoreSessionCubit extends MockCubit<CoreSessionState>
    implements CoreSessionCubit {}

class _MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group('CoreSessionGate', () {
    late _MockCoreSessionCubit sessionCubit;
    late _MockSpiritualNotebookBootstrapCubit bootstrapCubit;

    const childKey = ValueKey('gate-child');
    final readyTokens = CoreSessionTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      expiresAt: DateTime.utc(2026, 12, 7, 12),
      accountId: 'account-1',
    );

    setUp(() {
      sessionCubit = _MockCoreSessionCubit();
      bootstrapCubit = _MockSpiritualNotebookBootstrapCubit();

      when(() => sessionCubit.ensureSession()).thenAnswer((_) async {});
      when(
        () => sessionCubit.signedIn(forceRefresh: any(named: 'forceRefresh')),
      ).thenAnswer((_) async {});
      when(
        () => bootstrapCubit.load(force: any(named: 'force')),
      ).thenAnswer((_) async {});
      whenListen(
        bootstrapCubit,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapState(),
      );

      initGlobalProviderContainer([
        coreSessionCubitProvider.overrideWithValue(sessionCubit),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(
          bootstrapCubit,
        ),
      ]);
    });

    tearDown(resetGlobalProviderContainer);

    testWidgets('shows loading indicator while session is loading', (
      tester,
    ) async {
      whenListen(
        sessionCubit,
        const Stream<CoreSessionState>.empty(),
        initialState: const CoreSessionLoading(),
      );

      await pumpSpiritualNotebookApp(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );

      expect(find.byKey(CoreSessionGateKeys.loading), findsOneWidget);
      expect(find.byKey(childKey), findsNothing);
    });

    testWidgets(
      'shows not provisioned view when account is not provisioned yet',
      (tester) async {
        whenListen(
          sessionCubit,
          const Stream<CoreSessionState>.empty(),
          initialState: const CoreSessionNotProvisioned(),
        );

        await pumpSpiritualNotebookApp(
          tester,
          const CoreSessionGate(child: SizedBox(key: childKey)),
        );

        expect(find.byKey(CoreSessionGateKeys.notProvisioned), findsOneWidget);
        expect(find.byKey(childKey), findsNothing);
      },
    );

    testWidgets(
      'shows unavailable view and retries sign in with forceRefresh on tap',
      (tester) async {
        whenListen(
          sessionCubit,
          const Stream<CoreSessionState>.empty(),
          initialState: const CoreSessionUnavailable(
            message: 'تعذّر الاتصال بالخادم',
          ),
        );

        await pumpSpiritualNotebookApp(
          tester,
          const CoreSessionGate(child: SizedBox(key: childKey)),
        );

        expect(find.byKey(CoreSessionGateKeys.unavailable), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byKey(CoreSessionGateKeys.unavailable),
            matching: find.byType(FilledButton),
          ),
        );
        await tester.pump();

        verify(() => sessionCubit.signedIn(forceRefresh: true));
      },
    );

    testWidgets('shows signed out view when session is signed out', (
      tester,
    ) async {
      whenListen(
        sessionCubit,
        const Stream<CoreSessionState>.empty(),
        initialState: const CoreSessionSignedOut(),
      );

      await pumpSpiritualNotebookApp(
        tester,
        const CoreSessionGate(child: SizedBox(key: childKey)),
      );

      expect(find.byKey(CoreSessionGateKeys.signedOut), findsOneWidget);
      expect(find.byKey(childKey), findsNothing);
    });

    testWidgets(
      'shows child and triggers bootstrap load when session is ready',
      (
        tester,
      ) async {
        whenListen(
          sessionCubit,
          const Stream<CoreSessionState>.empty(),
          initialState: CoreSessionReady(tokens: readyTokens),
        );

        await pumpSpiritualNotebookApp(
          tester,
          const CoreSessionGate(child: SizedBox(key: childKey)),
        );

        expect(find.byKey(CoreSessionGateKeys.ready), findsOneWidget);
        expect(find.byKey(childKey), findsOneWidget);
        verify(() => bootstrapCubit.load());
      },
    );

    testWidgets(
      'switches immediately without animation when disableAnimations is enabled',
      (tester) async {
        final controller = StreamController<CoreSessionState>.broadcast();
        addTearDown(controller.close);
        whenListen(
          sessionCubit,
          controller.stream,
          initialState: const CoreSessionLoading(),
        );

        await pumpSpiritualNotebookApp(
          tester,
          const CoreSessionGate(child: SizedBox(key: childKey)),
          disableAnimations: true,
        );

        final switcher = tester.widget<AnimatedSwitcher>(
          find.byType(AnimatedSwitcher),
        );
        expect(switcher.duration, Duration.zero);

        controller.add(CoreSessionReady(tokens: readyTokens));
        await tester.pump();

        expect(find.byKey(CoreSessionGateKeys.ready), findsOneWidget);
        expect(find.byKey(CoreSessionGateKeys.loading), findsNothing);
      },
    );
  });
}
