import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('SpiritualNotebookBootstrapCubit', () {
    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;

    const profile = CoreProfile(
      id: 'profile-1',
      displayName: 'خادم تجريبي',
      role: 'servant',
      features: {'library'},
      pinProtected: false,
      programId: 'program-servant',
    );
    const servantsCohort = CoreCohort(
      id: 'cohort-servants',
      ref: 'servants-1',
      name: 'الخدام',
      kind: CoreCohortKind.servants,
      deleted: false,
    );
    const firstClassCohort = CoreCohort(
      id: 'cohort-class-1',
      ref: 'class-1',
      name: 'فصل أولى إعدادي',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const secondClassCohort = CoreCohort(
      id: 'cohort-class-2',
      ref: 'class-2',
      name: 'فصل تانية إعدادي',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    final program = ProgramCatalog.fromJson(const {
      'id': 'program-servant',
      'stage': 'servant',
      'skin': 'skin_servant',
      'version': 1,
      'version_id': 'v1',
    });

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
    });

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'loading fetches profile, cohorts, and program and selects the first non-servants cohort',
      build: () {
        when(
          () => notebookApi.getProfiles(),
        ).thenAnswer((_) async => const [profile]);
        when(() => supervisionApi.getCohorts()).thenAnswer(
          (_) async => const [
            servantsCohort,
            firstClassCohort,
            secondClassCohort,
          ],
        );
        when(
          () => notebookApi.getProgram(profile.programId!),
        ).thenAnswer((_) async => program);

        return SpiritualNotebookBootstrapCubit(
          notebookApi: notebookApi,
          supervisionApi: supervisionApi,
        );
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const SpiritualNotebookBootstrapState(isLoading: true),
        SpiritualNotebookBootstrapState(
          profile: profile,
          cohorts: const [servantsCohort, firstClassCohort, secondClassCohort],
          selectedCohort: firstClassCohort,
          program: program,
        ),
      ],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'selecting a cohort updates selectedCohort',
      build: () => SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
      ),
      seed: () => const SpiritualNotebookBootstrapState(
        cohorts: [servantsCohort, firstClassCohort, secondClassCohort],
        selectedCohort: firstClassCohort,
      ),
      act: (cubit) => cubit.selectCohort(secondClassCohort),
      expect: () => const [
        SpiritualNotebookBootstrapState(
          cohorts: [servantsCohort, firstClassCohort, secondClassCohort],
          selectedCohort: secondClassCohort,
        ),
      ],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'updating pending requests count updates state',
      build: () => SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
      ),
      act: (cubit) => cubit.setPendingRequestsCount(5),
      expect: () => const [
        SpiritualNotebookBootstrapState(pendingRequestsCount: 5),
      ],
    );
  });
}
