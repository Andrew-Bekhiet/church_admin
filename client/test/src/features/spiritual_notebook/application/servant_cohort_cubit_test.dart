import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );

  group('ServantCohortCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    final refreshedSummary = CohortSummary(
      cohortId: classCohort.id,
      day: '2026-12-02',
      items: [_CohortFixtures.member('person-1')],
    );

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantCohortCubit, ServantCohortState>(
      'loading a class shows its members and their names',
      build: () {
        final summary = CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: [_CohortFixtures.member('person-1')],
        );
        when(
          () => supervisionApi.getCohortSummary(classCohort.id),
        ).thenAnswer((_) async => summary);
        when(() => personResolver.resolveAll(any())).thenAnswer(
          (_) async => const {
            'person-1': ResolvedPersonInfo(
              personRef: 'person-1',
              displayName: 'ماركو مينا',
            ),
          },
        );

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      act: (cubit) => cubit.loadCohort(classCohort),
      verify: (cubit) => expect(
        cubit.state,
        ServantCohortLoaded(
          cohortId: classCohort.id,
          summary: CohortSummary(
            cohortId: classCohort.id,
            day: '2026-12-01',
            items: [_CohortFixtures.member('person-1')],
          ),
          directory: const {
            'person-1': ResolvedPersonInfo(
              personRef: 'person-1',
              displayName: 'ماركو مينا',
            ),
          },
          filter: ServantCohortFilter.all,
        ),
      ),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'a failed load reports the error',
      build: () {
        when(
          () => supervisionApi.getCohortSummary(classCohort.id),
        ).thenThrow(const CoreForbiddenException(message: 'no'));

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      act: (cubit) => cubit.loadCohort(classCohort),
      verify: (cubit) => expect(
        cubit.state,
        const ServantCohortLoadFailed(CoreForbiddenException(message: 'no')),
      ),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'pulling to refresh shows the members again under the filter picked',
      build: () {
        when(
          () => supervisionApi.getCohortSummary(classCohort.id),
        ).thenAnswer((_) async => refreshedSummary);

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      seed: () => ServantCohortLoaded(
        cohortId: classCohort.id,
        summary: CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: const [],
        ),
        directory: const {},
        filter: ServantCohortFilter.thirsty,
      ),
      act: (cubit) => cubit.loadCohort(classCohort),
      expect: () => [
        const ServantCohortLoading(),
        ServantCohortLoaded(
          cohortId: classCohort.id,
          summary: refreshedSummary,
          directory: const {},
          filter: ServantCohortFilter.thirsty,
        ),
      ],
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'picking a filter shows it',
      build: () => ServantCohortCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
        personResolver: personResolver,
      ),
      seed: () => ServantCohortLoaded(
        cohortId: classCohort.id,
        summary: CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: const [],
        ),
        directory: const {},
        filter: ServantCohortFilter.all,
      ),
      act: (cubit) => cubit.setFilter(ServantCohortFilter.thirsty),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantCohortLoaded>().having(
          (loaded) => loaded.filter,
          'filter',
          ServantCohortFilter.thirsty,
        ),
      ),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      '«شجّع المحتاجين» asks the Core to encourage everyone who needs it, with the '
      "servant's text",
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: classCohort.id,
            opId: any(named: 'opId'),
            allNeeding: true,
            text: 'وحشتونا',
          ),
        ).thenAnswer(
          (_) async => const EncouragementResult(
            sent: ['person-1', 'person-2'],
            skippedReasons: {},
          ),
        );

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      seed: () => ServantCohortLoaded(
        cohortId: classCohort.id,
        summary: CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: const [],
        ),
        directory: const {},
        filter: ServantCohortFilter.all,
      ),
      act: (cubit) => cubit.encourageAllNeeding(text: 'وحشتونا'),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantCohortEncouraged>().having(
          (encouraged) => encouraged.result.sent,
          'sent',
          ['person-1', 'person-2'],
        ),
      ),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'a refused «شجّع المحتاجين» reports why',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: classCohort.id,
            opId: any(named: 'opId'),
            allNeeding: true,
            text: any(named: 'text'),
          ),
        ).thenThrow(
          const CoreRateLimitedException(retryAfterSeconds: 60, message: ''),
        );

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      seed: () => ServantCohortLoaded(
        cohortId: classCohort.id,
        summary: CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: const [],
        ),
        directory: const {},
        filter: ServantCohortFilter.all,
      ),
      act: (cubit) => cubit.encourageAllNeeding(),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantCohortEncourageFailed>().having(
          (failed) => failed.error,
          'error',
          isA<CoreRateLimitedException>(),
        ),
      ),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'a second «شجّع المحتاجين» while the first is on its way sends nothing',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: classCohort.id,
            opId: any(named: 'opId'),
            allNeeding: true,
            text: any(named: 'text'),
          ),
        ).thenAnswer((_) => Completer<EncouragementResult>().future);

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      seed: () => ServantCohortLoaded(
        cohortId: classCohort.id,
        summary: CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: const [],
        ),
        directory: const {},
        filter: ServantCohortFilter.all,
      ),
      act: (cubit) {
        unawaited(cubit.encourageAllNeeding());
        unawaited(cubit.encourageAllNeeding());
      },
      verify: (_) => verify(
        () => supervisionApi.encourage(
          cohortId: classCohort.id,
          opId: any(named: 'opId'),
          allNeeding: true,
          text: any(named: 'text'),
        ),
      ).called(1),
    );
  });
}

abstract final class _CohortFixtures {
  static CohortMemberSummary member(
    String personRef, {
    bool linked = true,
    bool needsEncouragement = false,
    TreeThirstState thirst = TreeThirstState.watered,
  }) => CohortMemberSummary(
    personRef: personRef,
    linked: linked,
    markedToday: false,
    completeDaysLast7: 0,
    streak: 0,
    level: 1,
    part: 1,
    needsEncouragement: needsEncouragement,
    treeThirstState: thirst,
  );
}
