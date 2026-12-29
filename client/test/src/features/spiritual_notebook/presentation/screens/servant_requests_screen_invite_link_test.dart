import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_invite_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_invite.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../../home/support/recording_share_service.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantRequestsScreen', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const pendingLink = ServantRequestsFixtures.pendingLink;
    const joinedLink = ServantRequestsFixtures.joinedLink;
    const firstEdit = ServantRequestsFixtures.firstEdit;
    const invite = CohortInvite(token: 'invite-token-1');
    const viewerOfEveryClass = CoreUserRole(
      isPriest: false,
      churchWide: {CoreServantPermission.view},
      byCohortRef: {},
    );

    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    late MockCoreNotebookApi notebookApi;
    late RecordingShareService share;
    late SpiritualNotebookBootstrapCubit bootstrap;

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      notebookApi = MockCoreNotebookApi();
      share = RecordingShareService();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => const [firstClass, secondClass]);
      ServantRequestsFixtures.stubRequestsIn(
        supervisionApi,
        firstClass,
        linkRequests: [joinedLink],
      );
      ServantRequestsFixtures.stubRequestsIn(
        supervisionApi,
        secondClass,
        linkRequests: [pendingLink],
        editRequests: [firstEdit],
      );
      when(
        () => supervisionApi.createCohortInvite(
          cohortId: any(named: 'cohortId'),
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => invite);
      bootstrap = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => viewerOfEveryClass,
      );
      initGlobalProviderContainer([
        coreSupervisionApiProvider.overrideWithValue(supervisionApi),
        personDirectoryResolverProvider.overrideWithValue(personResolver),
        shareServiceProvider.overrideWithValue(share),
      ]);
    });

    tearDown(() async {
      await bootstrap.close();
      defaultTearDown();
    });

    Future<void> pumpScreen(WidgetTester tester) async {
      await bootstrap.load();
      await SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider.value(
          value: bootstrap,
          child: const ServantRequestsScreen(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapByKey(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    testWidgets('the invite link is made for the class he picks', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapByKey(
        tester,
        ServantRequestsInviteKeys.classFor(secondClass.id),
      );
      await tapByKey(tester, ServantRequestsInviteKeys.createButton);

      verify(
        () => supervisionApi.createCohortInvite(
          cohortId: secondClass.id,
          opId: any(named: 'opId'),
        ),
      );
      expect(
        tester
            .widget<Text>(find.byKey(ServantInviteLinkCardKeys.className))
            .data,
        secondClass.name,
      );
    });

    group('with a service of his among his cohorts', () {
      const service = ServantRequestsFixtures.service;

      setUp(() {
        when(
          () => supervisionApi.getCohorts(),
        ).thenAnswer((_) async => const [service, firstClass, secondClass]);
        ServantRequestsFixtures.stubRequestsIn(supervisionApi, service);
      });

      testWidgets('the invite is offered for his classes, never the service', (
        tester,
      ) async {
        await pumpScreen(tester);

        expect(
          find.byKey(ServantRequestsInviteKeys.classFor(service.id)),
          findsNothing,
        );
        expect(
          find.byKey(ServantRequestsInviteKeys.classFor(firstClass.id)),
          findsOneWidget,
        );
      });

      testWidgets('the invite starts on a class while the service is the '
          'selected cohort', (tester) async {
        await pumpScreen(tester);

        await tapByKey(tester, ServantRequestsInviteKeys.createButton);

        expect(bootstrap.state.selectedCohort, service);
        expect(
          tester
              .widget<Text>(find.byKey(ServantInviteLinkCardKeys.className))
              .data,
          firstClass.name,
        );
      });
    });

    testWidgets('copying the invite puts its link on the clipboard', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map<Object?, Object?>)['text']
                ?.toString();
          }

          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpScreen(tester);

      await tapByKey(tester, ServantRequestsInviteKeys.createButton);
      await tapByKey(tester, ServantInviteLinkCardKeys.copyButton);

      expect(copied, invite.shareableOn(CohortInvite.appLinkDomain));
    });

    testWidgets("sharing the invite shares its link under the youth app's "
        'name', (tester) async {
      await pumpScreen(tester);

      await tapByKey(tester, ServantRequestsInviteKeys.createButton);
      await tapByKey(tester, ServantInviteLinkCardKeys.shareButton);

      expect(
        share.sharedTexts.single,
        'انضم لفصل ${firstClass.name} في تطبيق خين اتفي:\n'
        '${invite.shareableOn(CohortInvite.appLinkDomain)}',
      );
    });
  });
}
