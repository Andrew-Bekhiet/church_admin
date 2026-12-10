import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('SpiritualNotebookBootstrapCubit', () {
    const profile = CoreProfile(
      id: 'profile-1',
      displayName: 'خادم تجريبي',
      role: CoreProfileRole.self,
      features: {CoreFeature.library, CoreFeature.notebook},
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
    const firstClass = CoreCohort(
      id: 'cohort-class-1',
      ref: 'class-1',
      name: 'فصل أولى إعدادي',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const secondClass = CoreCohort(
      id: 'cohort-class-2',
      ref: 'class-2',
      name: 'فصل تانية إعدادي',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const cohorts = [servantsCohort, firstClass, secondClass];
    const networkFailure = CoreNetworkException(message: 'Offline');
    const unreadableAnswer = FormatException('Unexpected character');
    const program = ProgramCatalog(
      id: 'program-servant',
      stage: 'servant',
      skin: 'skin_servant',
      version: 1,
      versionId: 'v1',
      items: [],
      levels: ProgramLevelsDef(
        count: 8,
        partsPerLevel: 3,
        daysPerPart: 120,
        names: [],
      ),
      treeStages: [],
      streak: ProgramStreakDef(
        countedItems: [],
        firstMilestones: [],
        milestoneEvery: 0,
      ),
    );

    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late StreamController<CoreForbiddenException> forbiddenResponses;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;
    late Completer<List<CoreProfile>> profilesReply;

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      forbiddenResponses = StreamController.broadcast();
      when(
        () => notebookApi.getProfiles(),
      ).thenAnswer((_) async => const [profile]);
      when(() => supervisionApi.getCohorts()).thenAnswer((_) async => cohorts);
      when(
        () => notebookApi.getProgram(program.id),
      ).thenAnswer((_) async => program);
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: forbiddenResponses.stream,
      );
    });

    tearDown(() => forbiddenResponses.close());

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'loading selects the first class, not the servants cohort',
      build: () => bootstrapCubit,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        const SpiritualNotebookBootstrapLoaded(
          profile: profile,
          cohorts: cohorts,
          selectedCohort: firstClass,
          program: program,
        ),
      ),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a first load that fails shows why',
      setUp: () => when(
        () => supervisionApi.getCohorts(),
      ).thenThrow(networkFailure),
      build: () => bootstrapCubit,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        const SpiritualNotebookBootstrapFailed(error: networkFailure),
      ),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a first load that failed loads again when tried again',
      setUp: () {
        final cohortAnswers = <Future<List<CoreCohort>> Function()>[
          () async => throw networkFailure,
          () async => cohorts,
        ];
        when(
          () => supervisionApi.getCohorts(),
        ).thenAnswer((_) => cohortAnswers.removeAt(0)());
      },
      build: () => bootstrapCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      verify: (cubit) => expect(cubit.state.cohorts, cohorts),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a first load whose answer cannot be read fails',
      setUp: () => when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => throw unreadableAnswer),
      build: () => bootstrapCubit,
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(cubit.state, isA<SpiritualNotebookBootstrapFailed>()),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'an answer that cannot be read is reported to the log',
      setUp: () => when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => throw unreadableAnswer),
      build: () => SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: forbiddenResponses.stream,
      ),
      act: (cubit) => cubit.load(),
      errors: () => [unreadableAnswer],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a forced reload keeps the class the user selected',
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(
        cohorts: cohorts,
        selectedCohort: secondClass,
      ),
      act: (cubit) => cubit.load(force: true),
      verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a reload whose program cannot be fetched keeps the previous program',
      setUp: () => when(
        () => notebookApi.getProgram(program.id),
      ).thenThrow(networkFailure),
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(
        profile: profile,
        cohorts: cohorts,
        selectedCohort: firstClass,
        program: program,
      ),
      act: (cubit) => cubit.load(force: true),
      verify: (cubit) => expect(cubit.state.program, program),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a load that answers after sign-out does not show the previous user',
      setUp: () {
        profilesReply = Completer();
        when(
          () => notebookApi.getProfiles(),
        ).thenAnswer((_) => profilesReply.future);
      },
      build: () => bootstrapCubit,
      act: (cubit) async {
        unawaited(cubit.load());
        cubit.reset();
        profilesReply.complete(const [profile]);
        await pumpEventQueue();
      },
      expect: () => const [
        SpiritualNotebookBootstrapLoading(),
        SpiritualNotebookBootstrapInitial(),
      ],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a 403 forbidden anywhere reloads the cohorts the user may follow',
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(
        cohorts: [firstClass],
        selectedCohort: firstClass,
      ),
      act: (cubit) => forbiddenResponses.add(
        const CoreForbiddenException(message: 'Assignment removed'),
      ),
      verify: (cubit) => expect(cubit.state.cohorts, cohorts),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'another 403 on the cohorts a 403 just reloaded reloads nothing',
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(
        profile: profile,
        cohorts: cohorts,
        selectedCohort: firstClass,
        program: program,
      ),
      act: (cubit) async {
        forbiddenResponses.add(
          const CoreForbiddenException(message: 'Assignment removed'),
        );
        await pumpEventQueue();
        forbiddenResponses.add(
          const CoreForbiddenException(message: 'Still refused'),
        );
        await pumpEventQueue();
      },
      expect: () => [
        isA<SpiritualNotebookBootstrapReloading>(),
        isA<SpiritualNotebookBootstrapLoaded>(),
      ],
    );
  });
}
