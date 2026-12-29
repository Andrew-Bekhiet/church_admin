import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_candidate.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_outcome_listener.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_join_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_link_request_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_content.dart';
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

    testWidgets('the requests hold their place while they are read', (
      tester,
    ) async {
      for (final cohort in [firstClass, secondClass]) {
        when(
          () => supervisionApi.getLinkRequests(cohort.id),
        ).thenAnswer((_) => Completer<Never>().future);
        when(
          () => supervisionApi.getEditRequests(cohort.id),
        ).thenAnswer((_) => Completer<Never>().future);
      }
      await bootstrap.load();

      await SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider.value(
          value: bootstrap,
          child: const ServantRequestsScreen(),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantRequestsViewKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('lists the join requests of all his classes, each with its '
        'class', (tester) async {
      await pumpScreen(tester);

      expect(
        find.byKey(ServantJoinRequestsListKeys.requestFor(joinedLink.id)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(
                ServantLinkRequestCardKeys.classNameFor(pendingLink.id),
              ),
            )
            .data,
        secondClass.name,
      );
    });

    testWidgets('«تعديل بيانات» lists the edit requests of all his classes', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapByKey(
        tester,
        ServantRequestsContentKeys.sectionFor(ServantRequestsSection.edit),
      );

      expect(
        find.byKey(ServantEditRequestsListKeys.requestFor(firstEdit.id)),
        findsOneWidget,
      );
    });

    testWidgets('«تمام، سيبه» takes him off the list and off the bell', (
      tester,
    ) async {
      when(
        () => supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) async => joinedLink);
      await pumpScreen(tester);

      await tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
      );

      expect(
        find.byKey(ServantJoinRequestsListKeys.requestFor(joinedLink.id)),
        findsNothing,
      );
      expect(bootstrap.state.pendingRequestsCount, 2);
    });

    testWidgets('«شيله من الفصل» asks first, then takes him out of the class', (
      tester,
    ) async {
      when(
        () => supervisionApi.rejectLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => joinedLink);
      await pumpScreen(tester);

      await tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.removeButtonFor(joinedLink.id),
      );
      await tapByKey(tester, ConfirmationDialogKeys.confirmButton);

      verify(
        () => supervisionApi.rejectLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
        ),
      );
      expect(
        find.byKey(ServantJoinRequestsListKeys.requestFor(joinedLink.id)),
        findsNothing,
      );
    });

    testWidgets('backing out of «شيله من الفصل» keeps him in the class', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.removeButtonFor(joinedLink.id),
      );
      await tapByKey(tester, ConfirmationDialogKeys.cancelButton);

      verifyNever(
        () => supervisionApi.rejectLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
        ),
      );
      expect(
        find.byKey(ServantJoinRequestsListKeys.requestFor(joinedLink.id)),
        findsOneWidget,
      );
    });

    testWidgets('confirming the sure matches says how many, in Arabic words', (
      tester,
    ) async {
      ServantRequestsFixtures.stubRequestsIn(
        supervisionApi,
        firstClass,
        linkRequests: [ServantRequestsFixtures.provisionalLink],
      );
      when(
        () => supervisionApi.approveAllLinkRequests(
          cohortId: firstClass.id,
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => 2);
      await pumpScreen(tester);

      await tapByKey(tester, ServantJoinRequestsListKeys.approveAllButton);

      expect(
        tester
            .widget<Text>(
              find.byKey(ServantRequestsOutcomeListenerKeys.outcomeMessage),
            )
            .data,
        'تم تأكيد طلبين',
      );
    });

    testWidgets('the people he picks from show their birth dates left to '
        'right', (tester) async {
      const twoMatches = LinkRequest(
        id: 'link-two-matches',
        state: LinkRequestState.pending,
        tier: LinkRequestTier.medium,
        twin: false,
        source: LinkRequestSource.join,
        typedName: 'مريم جرجس',
        held: [
          LinkRequestCandidate(
            personRef: '5513',
            name: 'مريم جرجس',
            birthDate: '2012-03-15',
          ),
          LinkRequestCandidate(
            personRef: '5514',
            name: 'مريم جرجس',
            birthDate: '2014-07-02',
          ),
        ],
      );
      ServantRequestsFixtures.stubRequestsIn(
        supervisionApi,
        secondClass,
        linkRequests: [twoMatches],
      );
      tester.view
        ..physicalSize = const Size(800, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpScreen(tester);

      await tapByKey(
        tester,
        ServantLinkRequestCardKeys.approveFor(twoMatches.id),
      );

      expect(
        [
          for (final candidate in twoMatches.held)
            tester
                .widget<Text>(
                  find.byKey(
                    ServantRequestsViewKeys.candidateDetailFor(
                      candidate.personRef ?? '',
                    ),
                  ),
                )
                .data,
        ],
        [
          for (final candidate in twoMatches.held)
            candidate.birthDate?.leftToRightDate,
        ],
      );
    });
  });
}
