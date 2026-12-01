import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  group('ServantClassCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;

    const activeMember = CohortMemberSummary(
      personRef: 'person-1',
      linked: true,
      markedToday: true,
      completeDays7d: 6,
      streak: 5,
      level: 2,
      part: 1,
      needsEncouragement: false,
      treeThirstState: TreeThirstState.watered,
    );
    const thirstyFollowUpMember = CohortMemberSummary(
      personRef: 'person-2',
      linked: true,
      markedToday: false,
      completeDays7d: 1,
      streak: 0,
      level: 1,
      part: 1,
      needsEncouragement: true,
      treeThirstState: TreeThirstState.wilting,
    );
    const unlinkedMember = CohortMemberSummary(
      personRef: 'person-3',
      linked: false,
      markedToday: false,
      completeDays7d: 0,
      streak: 0,
      level: 1,
      part: 1,
      needsEncouragement: false,
      treeThirstState: TreeThirstState.thirsty,
    );
    const summary = CohortSummary(
      cohortId: 'cohort-1',
      day: '2026-12-01',
      items: [activeMember, thirstyFollowUpMember, unlinkedMember],
    );
    const directory = {
      'person-1': ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'ماركو مينا',
        isCoreOnly: false,
      ),
      'person-2': ResolvedPersonInfo(
        personRef: 'person-2',
        displayName: 'كيرلس بولس',
        isCoreOnly: false,
      ),
      'person-3': ResolvedPersonInfo(
        personRef: 'person-3',
        displayName: 'مريم جرجس',
        isCoreOnly: false,
      ),
    };

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
    });

    blocTest<ServantClassCubit, ServantClassState>(
      'loading a cohort resolves member names and exposes summary counts',
      build: () {
        when(
          () => supervisionApi.getCohortSummary(summary.cohortId),
        ).thenAnswer((_) async => summary);
        when(
          () => personResolver.resolveAll(any()),
        ).thenAnswer((_) async => directory);

        return ServantClassCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      act: (cubit) => cubit.loadCohort(summary.cohortId),
      expect: () => const [
        ServantClassState(isLoading: true),
        ServantClassState(summary: summary, directory: directory),
      ],
      verify: (cubit) {
        final loadedSummary = cubit.state.summary;
        expect(loadedSummary?.linkedCount, 2);
        expect(loadedSummary?.markedTodayCount, 1);
        expect(loadedSummary?.needsEncouragementCount, 1);
      },
    );

    blocTest<ServantClassCubit, ServantClassState>(
      'filtering by needsFollowUp returns only members needing encouragement',
      build: () => ServantClassCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
      ),
      seed: () => const ServantClassState(
        summary: summary,
        directory: directory,
      ),
      act: (cubit) => cubit.setFilter(ServantClassFilter.needsFollowUp),
      expect: () => const [
        ServantClassState(
          summary: summary,
          directory: directory,
          filter: ServantClassFilter.needsFollowUp,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.filteredMembers, const [thirstyFollowUpMember]);
      },
    );

    blocTest<ServantClassCubit, ServantClassState>(
      'filtering by thirsty returns only linked members whose tree needs attention',
      build: () => ServantClassCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
      ),
      seed: () => const ServantClassState(
        summary: summary,
        directory: directory,
      ),
      act: (cubit) => cubit.setFilter(ServantClassFilter.thirsty),
      expect: () => const [
        ServantClassState(
          summary: summary,
          directory: directory,
          filter: ServantClassFilter.thirsty,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.filteredMembers, const [thirstyFollowUpMember]);
      },
    );

    blocTest<ServantClassCubit, ServantClassState>(
      'filtering by notLinked returns only unlinked members',
      build: () => ServantClassCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
      ),
      seed: () => const ServantClassState(
        summary: summary,
        directory: directory,
      ),
      act: (cubit) => cubit.setFilter(ServantClassFilter.notLinked),
      expect: () => const [
        ServantClassState(
          summary: summary,
          directory: directory,
          filter: ServantClassFilter.notLinked,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.filteredMembers, const [unlinkedMember]);
      },
    );
  });
}
