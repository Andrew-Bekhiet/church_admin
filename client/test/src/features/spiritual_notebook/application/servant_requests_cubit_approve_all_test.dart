import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

void main() {
  group('ServantRequestsCubit', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const provisionalLink = ServantRequestsFixtures.provisionalLink;
    const pendingLink = ServantRequestsFixtures.pendingLink;
    const offline = CoreNetworkException(message: 'offline');

    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    late List<LinkRequest> waiting;

    ServantRequestsCubit buildCubit() => ServantRequestsCubit(
      supervisionApi: supervisionApi,
      personResolver: personResolver,
    );

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approve-all confirms in each class that has a provisional link and '
      'reports how many on the refreshed list',
      setUp: () {
        int listings = 0;
        when(() => supervisionApi.getLinkRequests(firstClass.id)).thenAnswer(
          (_) async => listings++ == 0 ? const [provisionalLink] : const [],
        );
        when(
          () => supervisionApi.getEditRequests(any()),
        ).thenAnswer((_) async => const []);
        when(
          () => supervisionApi.getLinkRequests(secondClass.id),
        ).thenAnswer((_) async => const [pendingLink]);
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: firstClass.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => 1);
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass, secondClass]);
        await cubit.approveAllLinks();
      },
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            linkRequests: [
              CohortRequest(cohort: secondClass, request: pendingLink),
            ],
            editRequests: [],
            directory: {},
          ),
          const LinkRequestsApprovedAll(1),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving all again for other requests takes a new op_id',
      setUp: () {
        waiting = const [provisionalLink];
        when(
          () => supervisionApi.getLinkRequests(firstClass.id),
        ).thenAnswer((_) async => waiting);
        when(
          () => supervisionApi.getEditRequests(any()),
        ).thenAnswer((_) async => const []);
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: firstClass.id,
            opId: any(named: 'opId'),
          ),
        ).thenThrow(offline);
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass]);
        await cubit.approveAllLinks();
        waiting = const [
          LinkRequest(
            id: 'link-3',
            state: LinkRequestState.provisional,
            tier: LinkRequestTier.high,
            twin: false,
            source: LinkRequestSource.join,
            typedName: 'كيرلس عادل',
            held: [],
          ),
        ];
        await cubit.load(const [firstClass]);
        await cubit.approveAllLinks();
      },
      verify: (_) => expect(
        verify(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: firstClass.id,
            opId: captureAny(named: 'opId'),
          ),
        ).captured.toSet(),
        hasLength(2),
      ),
    );
  });
}
