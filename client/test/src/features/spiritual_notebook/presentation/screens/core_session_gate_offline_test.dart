import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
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
