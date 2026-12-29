import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_bell_action.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_bell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../support/servant_requests_fixtures.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantRequestsBellAction', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const viewerOfEveryClass = CoreUserRole(
      isPriest: false,
      churchWide: {CoreServantPermission.view},
      byCohortRef: {},
    );
    const servantsLeader = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {CoreServantPermission.followServants},
      },
    );
    final readyTokens = CoreSessionTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      expiresAt: DateTime.utc(2026, 12, 8, 12),
      accountId: 'account-1',
      firebaseUid: 'uid-servant-a',
    );

    late MockCoreSessionManager sessionManager;
    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late CoreSessionCubit sessionCubit;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;
    late CoreUserRole role;
    late KaiselRouterConfig<AppRoute> router;

    setUp(() {
      sessionManager = MockCoreSessionManager();
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      role = viewerOfEveryClass;
      when(
        () => sessionManager.sessionLost,
      ).thenAnswer((_) => const Stream.empty());
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) async => readyTokens);
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => const [firstClass, secondClass]);
      ServantRequestsFixtures.stubRequestsIn(
        supervisionApi,
        firstClass,
        linkRequests: [ServantRequestsFixtures.provisionalLink],
        editRequests: [ServantRequestsFixtures.firstEdit],
      );
      ServantRequestsFixtures.stubRequestsIn(
        supervisionApi,
        secondClass,
        linkRequests: [ServantRequestsFixtures.joinedLink],
      );
      sessionCubit = CoreSessionCubit(
        sessionManager: sessionManager,
        connectivity: const Stream.empty(),
      );
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => role,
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
      defaultTearDown();
    });

    Future<void> pumpHome(WidgetTester tester) async {
      router = KaiselRouterConfig<AppRoute>(
        initial: const HomeScreenRoute(),
        builder: (context, route) => switch (route) {
          HomeScreenRoute() => Scaffold(
            appBar: AppBar(actions: const [ServantRequestsBellAction()]),
          ),
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'counts the join and edit requests waiting in all his classes',
      (
        tester,
      ) async {
        await pumpHome(tester);

        expect(
          tester.widget<Text>(find.byKey(ServantRequestsBellKeys.badge)).data,
          3.inArabicDigits,
        );
      },
    );

    testWidgets('shows the bell without a count when nothing waits', (
      tester,
    ) async {
      ServantRequestsFixtures.stubRequestsIn(supervisionApi, firstClass);
      ServantRequestsFixtures.stubRequestsIn(supervisionApi, secondClass);

      await pumpHome(tester);

      expect(find.byKey(ServantRequestsBellKeys.self), findsOneWidget);
      expect(find.byKey(ServantRequestsBellKeys.badge), findsNothing);
    });

    testWidgets('shows no bell while his notebook session is not ready', (
      tester,
    ) async {
      when(() => sessionManager.restoreOrEndStoredSession())
          .thenAnswer((_) async => null);
      when(() => sessionManager.exchange()).thenThrow(
        const CoreUserNotProvisionedException(message: 'Not synced'),
      );

      await pumpHome(tester);

      expect(find.byKey(ServantRequestsBellKeys.self), findsNothing);
    });

    testWidgets('shows no bell to a user with no class to review', (
      tester,
    ) async {
      role = servantsLeader;

      await pumpHome(tester);

      expect(find.byKey(ServantRequestsBellKeys.self), findsNothing);
    });

    testWidgets('tapping the bell opens «الطلبات»', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.byKey(ServantRequestsBellKeys.self));
      await tester.pumpAndSettle();

      expect(router.router.stack.last, const ServantRequestsRoute());
    });
  });
}
