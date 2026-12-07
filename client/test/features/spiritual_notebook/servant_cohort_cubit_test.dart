import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'servants-1',
    ref: 'svc:service-1:servants',
    name: 'خدام ابتدائي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );

  group('ServantCohortCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantCohortCubit, ServantCohortState>(
      'loading a class shows its members, their names and the link requests '
      'waiting on it',
      build: () {
        final summary = CohortSummary(
          cohortId: classCohort.id,
          day: '2026-12-01',
          items: [_CohortFixtures.member('person-1')],
        );
        when(
          () => supervisionApi.getCohortSummary(classCohort.id),
        ).thenAnswer((_) async => summary);
        when(
          () => supervisionApi.getLinkRequests(classCohort.id),
        ).thenAnswer(
          (_) async => const [
            LinkRequest(
              id: 'link-1',
              state: LinkRequestState.pending,
              tier: LinkRequestTier.medium,
              twin: false,
              source: LinkRequestSource.join,
              typedName: 'مريم',
              held: [],
            ),
          ],
        );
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
          pendingLinkRequests: 1,
        ),
      ),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'a servants cohort has no link requests to count',
      build: () {
        when(() => supervisionApi.getCohortSummary(servantsCohort.id))
            .thenAnswer(
              (_) async => CohortSummary(
                cohortId: servantsCohort.id,
                day: '2026-12-01',
                items: const [],
              ),
            );

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      act: (cubit) => cubit.loadCohort(servantsCohort),
      verify: (cubit) {
        expect(
          cubit.state,
          isA<ServantCohortLoaded>().having(
            (loaded) => loaded.pendingLinkRequests,
            'pendingLinkRequests',
            isNull,
          ),
        );
        verifyNever(() => supervisionApi.getLinkRequests(any()));
      },
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'a failed load reports the error',
      build: () {
        when(
          () => supervisionApi.getCohortSummary(classCohort.id),
        ).thenThrow(const CoreForbiddenException(message: 'no'));

        return ServantCohortCubit(
          supervisionApi: supervisionApi,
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
      'picking a filter shows it',
      build: () => ServantCohortCubit(
        supervisionApi: supervisionApi,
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
      '«شجّع الكل» asks the Core to encourage everyone who needs it, with the '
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
      'a refused «شجّع الكل» reports why',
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
