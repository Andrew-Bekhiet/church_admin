import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

void main() {
  group('ServantRequestsCubit', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const service = ServantRequestsFixtures.service;
    const provisionalLink = ServantRequestsFixtures.provisionalLink;
    const pendingLink = ServantRequestsFixtures.pendingLink;
    const firstEdit = ServantRequestsFixtures.firstEdit;
    const secondEdit = ServantRequestsFixtures.secondEdit;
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
      'loading his classes lists their requests, each with the class it '
      'waits in, and Church Admin records of the edit requesters',
      setUp: () {
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          firstClass,
          linkRequests: [provisionalLink],
          editRequests: [firstEdit],
        );
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          secondClass,
          linkRequests: [pendingLink],
        );
        when(() => personResolver.resolveAll(any())).thenAnswer(
          (_) async => {
            firstEdit.personRef: ResolvedPersonInfo(
              personRef: firstEdit.personRef,
              displayName: firstEdit.displayName,
            ),
          },
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.load(const [firstClass, secondClass]),
      skip: 1,
      expect: () => [
        ServantRequestsLoaded(
          linkRequests: const [
            CohortRequest(cohort: firstClass, request: provisionalLink),
            CohortRequest(cohort: secondClass, request: pendingLink),
          ],
          editRequests: const [
            CohortRequest(cohort: firstClass, request: firstEdit),
          ],
          directory: {
            firstEdit.personRef: ResolvedPersonInfo(
              personRef: firstEdit.personRef,
              displayName: firstEdit.displayName,
            ),
          },
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a request his service lists with its class shows once, with the class',
      setUp: () {
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          service,
          linkRequests: [provisionalLink],
          editRequests: [firstEdit],
        );
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          firstClass,
          linkRequests: [provisionalLink],
          editRequests: [firstEdit],
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.load(const [service, firstClass]),
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          linkRequests: [
            CohortRequest(cohort: firstClass, request: provisionalLink),
          ],
          editRequests: [
            CohortRequest(cohort: firstClass, request: firstEdit),
          ],
          directory: {},
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a load that fails says why',
      setUp: () {
        when(
          () => supervisionApi.getLinkRequests(firstClass.id),
        ).thenThrow(offline);
        when(
          () => supervisionApi.getEditRequests(firstClass.id),
        ).thenAnswer((_) async => const []);
      },
      build: buildCubit,
      act: (cubit) => cubit.load(const [firstClass]),
      expect: () => const [
        ServantRequestsLoading(),
        ServantRequestsLoadFailed(offline),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving a link request takes it off the list and reports it',
      setUp: () => when(
        () => supervisionApi.approveLinkRequest(
          requestId: provisionalLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) async => provisionalLink),
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [
          CohortRequest(cohort: firstClass, request: provisionalLink),
          CohortRequest(cohort: secondClass, request: pendingLink),
        ],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) => cubit.approveLink(provisionalLink),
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
          LinkRequestApproved(provisionalLink.typedName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'rejecting an edit request sends the reason, takes it off the list and '
      'reports it',
      setUp: () => when(
        () => supervisionApi.rejectEditRequest(
          requestId: secondEdit.id,
          opId: any(named: 'opId'),
          reason: 'كلمني الأول',
        ),
      ).thenAnswer((_) async => secondEdit),
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [],
        editRequests: [
          CohortRequest(cohort: firstClass, request: firstEdit),
          CohortRequest(cohort: secondClass, request: secondEdit),
        ],
        directory: {},
      ),
      act: (cubit) => cubit.rejectEdit(secondEdit, reason: 'كلمني الأول'),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            linkRequests: [],
            editRequests: [
              CohortRequest(cohort: firstClass, request: firstEdit),
            ],
            directory: {},
          ),
          EditRequestRejected(secondEdit.displayName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving the edit of a Church Admin person says the change waits for '
      'Church Admin',
      setUp: () =>
          when(
            () => supervisionApi.approveEditRequest(
              requestId: firstEdit.id,
              opId: any(named: 'opId'),
            ),
          ).thenAnswer(
            (_) async => EditRequest(
              id: firstEdit.id,
              personRef: firstEdit.personRef,
              displayName: firstEdit.displayName,
              state: 'approved',
              changes: firstEdit.changes,
              current: firstEdit.current,
              appliedIn: 'church_admin',
            ),
          ),
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [],
        editRequests: [CohortRequest(cohort: firstClass, request: firstEdit)],
        directory: {},
      ),
      act: (cubit) => cubit.approveEdit(firstEdit),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            linkRequests: [],
            editRequests: [],
            directory: {},
          ),
          EditRequestApproved(firstEdit.displayName, waitsForChurchAdmin: true),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a failed approval keeps the request on the list and reports the failure',
      setUp: () => when(
        () => supervisionApi.approveLinkRequest(
          requestId: provisionalLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenThrow(const CoreServerException(code: 'internal', message: '')),
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [
          CohortRequest(cohort: firstClass, request: provisionalLink),
        ],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) => cubit.approveLink(provisionalLink),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionFailed.from(
          const ServantRequestsLoaded(
            linkRequests: [
              CohortRequest(cohort: firstClass, request: provisionalLink),
            ],
            editRequests: [],
            directory: {},
          ),
          const CoreServerException(code: 'internal', message: ''),
        ),
      ),
    );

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

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a new invite link shows on the class it was made for',
      setUp: () => when(
        () => supervisionApi.createCohortInvite(
          cohortId: secondClass.id,
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => const CohortInvite(token: 'token-1')),
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) => cubit.createInvite(secondClass),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantRequestsLoaded>().having(
          (loaded) => loaded.invites,
          'invites',
          {secondClass.id: const CohortInvite(token: 'token-1')},
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'an invite link made on the screen stays when his classes change',
      setUp: () {
        ServantRequestsFixtures.stubRequestsIn(supervisionApi, firstClass);
        ServantRequestsFixtures.stubRequestsIn(supervisionApi, secondClass);
        when(
          () => supervisionApi.createCohortInvite(
            cohortId: secondClass.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => const CohortInvite(token: 'token-1'));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [secondClass]);
        await cubit.createInvite(secondClass);
        await cubit.load(const [firstClass, secondClass]);
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantRequestsLoaded>().having(
          (loaded) => loaded.invites,
          'invites',
          {secondClass.id: const CohortInvite(token: 'token-1')},
        ),
      ),
    );
  });
}
