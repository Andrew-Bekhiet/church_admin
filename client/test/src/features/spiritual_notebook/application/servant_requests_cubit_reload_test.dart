import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

void main() {
  group('ServantRequestsCubit listing again', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const provisionalLink = ServantRequestsFixtures.provisionalLink;
    const pendingLink = ServantRequestsFixtures.pendingLink;
    const offline = CoreNetworkException(message: 'offline');
    const firstClassListed = ServantRequestsLoaded(
      linkRequests: [
        CohortRequest(cohort: firstClass, request: provisionalLink),
        CohortRequest(cohort: firstClass, request: pendingLink),
      ],
      editRequests: [],
      directory: {},
    );
    const pendingListed = ServantRequestsLoaded(
      linkRequests: [CohortRequest(cohort: firstClass, request: pendingLink)],
      editRequests: [],
      directory: {},
    );

    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    late StreamController<List<CoreCohort>> classes;

    ServantRequestsCubit buildCubit() => ServantRequestsCubit(
      supervisionApi: supervisionApi,
      personResolver: personResolver,
    );

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      classes = StreamController.broadcast();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
      when(
        () => supervisionApi.getEditRequests(any()),
      ).thenAnswer((_) async => const []);
    });

    tearDown(() => classes.close());

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      "a change of his classes lists the new classes' requests",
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
      },
      build: buildCubit,
      act: (cubit) async {
        cubit.followCohorts(classes.stream);
        classes.add(const [firstClass]);
        await pumpEventQueue();
        classes.add(const [secondClass]);
        await pumpEventQueue();
      },
      expect: () => const [
        ServantRequestsLoading(),
        ServantRequestsLoaded(
          linkRequests: [
            CohortRequest(cohort: firstClass, request: provisionalLink),
          ],
          editRequests: [],
          directory: {},
        ),
        ServantRequestsLoading(),
        ServantRequestsLoaded(
          linkRequests: [
            CohortRequest(cohort: secondClass, request: pendingLink),
          ],
          editRequests: [],
          directory: {},
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      "trying again after a failed load lists the same classes' requests",
      setUp: () {
        int listings = 0;
        when(() => supervisionApi.getLinkRequests(firstClass.id)).thenAnswer(
          (_) async => listings++ == 0 ? throw offline : const [pendingLink],
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass]);
        await cubit.refresh();
      },
      expect: () => const [
        ServantRequestsLoading(),
        ServantRequestsLoadFailed(offline),
        ServantRequestsLoading(),
        pendingListed,
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'listing again keeps the requests shown until the new list comes',
      setUp: () {
        int listings = 0;
        when(() => supervisionApi.getLinkRequests(firstClass.id)).thenAnswer(
          (_) async => listings++ == 0
              ? const [provisionalLink, pendingLink]
              : const [pendingLink],
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(const [firstClass]);
        await cubit.refresh();
      },
      expect: () => const [
        ServantRequestsLoading(),
        firstClassListed,
        pendingListed,
      ],
    );
  });
}
