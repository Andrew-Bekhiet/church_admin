import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

void main() {
  group('ServantRequestsCubit races and retries', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const provisionalLink = ServantRequestsFixtures.provisionalLink;
    const pendingLink = ServantRequestsFixtures.pendingLink;
    const firstEdit = ServantRequestsFixtures.firstEdit;
    const conflict = CoreConflictException(message: 'decided');
    const provisionalListed = ServantRequestsLoaded(
      linkRequests: [
        CohortRequest(cohort: firstClass, request: provisionalLink),
      ],
      editRequests: [],
      directory: {},
    );

    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    late Completer<int> pendingApproveAll;
    late Completer<List<LinkRequest>> pendingLinks;

    ServantRequestsCubit buildCubit() => ServantRequestsCubit(
      supervisionApi: supervisionApi,
      personResolver: personResolver,
    );

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      pendingApproveAll = Completer();
      pendingLinks = Completer();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a second decision while the first is on its way sends nothing',
      setUp: () => when(
        () => supervisionApi.approveLinkRequest(
          requestId: any(named: 'requestId'),
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) => Completer<LinkRequest>().future),
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [
          CohortRequest(cohort: firstClass, request: provisionalLink),
          CohortRequest(cohort: secondClass, request: pendingLink),
        ],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) {
        unawaited(cubit.approveLink(provisionalLink));
        unawaited(cubit.approveLink(pendingLink));
      },
      verify: (_) => verifyNever(
        () => supervisionApi.approveLinkRequest(
          requestId: pendingLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'an invite link asked for while a decision is on its way is not made',
      setUp: () {
        when(
          () => supervisionApi.approveLinkRequest(
            requestId: any(named: 'requestId'),
            opId: any(named: 'opId'),
            personRef: any(named: 'personRef'),
          ),
        ).thenAnswer((_) => Completer<LinkRequest>().future);
        when(
          () => supervisionApi.createCohortInvite(
            cohortId: any(named: 'cohortId'),
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) => Completer<CohortInvite>().future);
      },
      build: buildCubit,
      seed: () => provisionalListed,
      act: (cubit) {
        unawaited(cubit.approveLink(provisionalLink));
        unawaited(cubit.createInvite(secondClass));
      },
      expect: () => [ServantRequestsSubmitting.from(provisionalListed)],
      verify: (_) => verifyNever(
        () => supervisionApi.createCohortInvite(
          cohortId: secondClass.id,
          opId: any(named: 'opId'),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'retrying a decision whose answer was lost sends the same op_id',
      setUp: () {
        int calls = 0;
        when(
          () => supervisionApi.approveEditRequest(
            requestId: firstEdit.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async {
          calls++;
          if (calls == 1) throw const CoreNetworkException(message: 'offline');

          return firstEdit;
        });
      },
      build: buildCubit,
      seed: () => const ServantRequestsLoaded(
        linkRequests: [],
        editRequests: [CohortRequest(cohort: firstClass, request: firstEdit)],
        directory: {},
      ),
      act: (cubit) async {
        await cubit.approveEdit(firstEdit);
        await cubit.approveEdit(firstEdit);
      },
      verify: (_) {
        final opIds = verify(
          () => supervisionApi.approveEditRequest(
            requestId: firstEdit.id,
            opId: captureAny(named: 'opId'),
          ),
        ).captured;
        expect(opIds.toSet(), hasLength(1));
      },
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a request decided the other way meanwhile (409) lists the requests again',
      setUp: () {
        int listings = 0;
        when(() => supervisionApi.getLinkRequests(firstClass.id)).thenAnswer(
          (_) async => listings++ == 0
              ? const [provisionalLink, pendingLink]
              : const [pendingLink],
        );
        when(
          () => supervisionApi.getEditRequests(firstClass.id),
        ).thenAnswer((_) async => const []);
        when(
          () => supervisionApi.rejectLinkRequest(
            requestId: provisionalLink.id,
            opId: any(named: 'opId'),
          ),
        ).thenThrow(conflict);
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass]);
        await cubit.rejectLink(provisionalLink);
      },
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          linkRequests: [
            CohortRequest(cohort: firstClass, request: pendingLink),
          ],
          editRequests: [],
          directory: {},
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'an approve-all answered after his classes changed leaves the new '
      "classes' requests shown",
      setUp: () {
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          firstClass,
          linkRequests: [provisionalLink],
        );
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          secondClass,
          linkRequests: [pendingLink],
        );
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: firstClass.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) => pendingApproveAll.future);
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass]);
        final approving = cubit.approveAllLinks();
        await cubit.load(const [secondClass]);
        pendingApproveAll.complete(1);
        await approving;
      },
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          linkRequests: [
            CohortRequest(cohort: secondClass, request: pendingLink),
          ],
          editRequests: [],
          directory: {},
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a slower answer for the classes shown before is dropped',
      setUp: () {
        when(
          () => supervisionApi.getLinkRequests(firstClass.id),
        ).thenAnswer((_) => pendingLinks.future);
        when(
          () => supervisionApi.getEditRequests(firstClass.id),
        ).thenAnswer((_) async => const []);
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          secondClass,
          linkRequests: [pendingLink],
        );
      },
      build: buildCubit,
      act: (cubit) async {
        final first = cubit.load(const [firstClass]);
        await cubit.load(const [secondClass]);
        pendingLinks.complete(const [provisionalLink]);
        await first;
      },
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          linkRequests: [
            CohortRequest(cohort: secondClass, request: pendingLink),
          ],
          editRequests: [],
          directory: {},
        ),
      ),
    );
  });
}
