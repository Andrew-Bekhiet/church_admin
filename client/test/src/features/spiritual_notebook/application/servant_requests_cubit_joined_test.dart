import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

void main() {
  group('ServantRequestsCubit with joins from the class link', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const provisionalLink = ServantRequestsFixtures.provisionalLink;
    const joinedLink = ServantRequestsFixtures.joinedLink;
    const listed = ServantRequestsLoaded(
      linkRequests: [
        CohortRequest(cohort: firstClass, request: provisionalLink),
        CohortRequest(cohort: secondClass, request: joinedLink),
      ],
      editRequests: [],
      directory: {},
    );

    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;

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
      '«تمام، سيبه» keeps him in the class and takes him off the list',
      setUp: () => when(
        () => supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) async => joinedLink),
      build: buildCubit,
      seed: () => listed,
      act: (cubit) => cubit.keepJoined(joinedLink),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          listed.withoutLink(joinedLink.id),
          JoinedByLinkKept(joinedLink.typedName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      '«شيله من الفصل» takes him out of the class and off the list',
      setUp: () => when(
        () => supervisionApi.rejectLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => joinedLink),
      build: buildCubit,
      seed: () => listed,
      act: (cubit) => cubit.removeJoined(joinedLink),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          listed.withoutLink(joinedLink.id),
          JoinedByLinkRemoved(joinedLink.typedName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a failed «شيله من الفصل» keeps him on the list',
      setUp: () => when(
        () => supervisionApi.rejectLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
        ),
      ).thenThrow(const CoreNetworkException(message: 'offline')),
      build: buildCubit,
      seed: () => listed,
      act: (cubit) => cubit.removeJoined(joinedLink),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionFailed.from(
          listed,
          const CoreNetworkException(message: 'offline'),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      '«تمام، سيبه» while another decision is on its way sends nothing',
      setUp: () => when(
        () => supervisionApi.approveLinkRequest(
          requestId: any(named: 'requestId'),
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) => Completer<LinkRequest>().future),
      build: buildCubit,
      seed: () => listed,
      act: (cubit) {
        unawaited(cubit.approveLink(provisionalLink));
        unawaited(cubit.keepJoined(joinedLink));
      },
      expect: () => [ServantRequestsSubmitting.from(listed)],
      verify: (_) => verifyNever(
        () => supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      '«شيله من الفصل» while another decision is on its way sends nothing',
      setUp: () => when(
        () => supervisionApi.rejectLinkRequest(
          requestId: any(named: 'requestId'),
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) => Completer<LinkRequest>().future),
      build: buildCubit,
      seed: () => listed,
      act: (cubit) {
        unawaited(cubit.rejectLink(provisionalLink));
        unawaited(cubit.removeJoined(joinedLink));
      },
      expect: () => [ServantRequestsSubmitting.from(listed)],
      verify: (_) => verifyNever(
        () => supervisionApi.rejectLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approve-all is not sent to a class whose only join came from its link',
      setUp: () {
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          firstClass,
          linkRequests: [provisionalLink],
        );
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          secondClass,
          linkRequests: [joinedLink],
        );
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: any(named: 'cohortId'),
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => 1);
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass, secondClass]);
        await cubit.approveAllLinks();
      },
      verify: (_) => verifyNever(
        () => supervisionApi.approveAllLinkRequests(
          cohortId: secondClass.id,
          opId: any(named: 'opId'),
        ),
      ),
    );

    test('a list of joins from the class link alone has nothing for '
        'approve-all', () {
      const onlyJoined = ServantRequestsLoaded(
        linkRequests: [CohortRequest(cohort: firstClass, request: joinedLink)],
        editRequests: [],
        directory: {},
      );

      expect(onlyJoined.cohortsToApproveAll, isEmpty);
    });
  });
}
