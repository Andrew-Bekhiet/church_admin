import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_streak_def.dart';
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
    const viewerOfEveryClass = CoreUserRole(
      isPriest: false,
      churchWide: {CoreServantPermission.view},
      byCohortRef: {},
    );

    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late StreamController<CoreForbiddenException> forbiddenResponses;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;
    late CoreUserRole currentRole;

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      forbiddenResponses = StreamController.broadcast();
      currentRole = viewerOfEveryClass;
      when(
        () => notebookApi.getProfiles(),
      ).thenAnswer((_) async => const [profile]);
      when(() => supervisionApi.getCohorts()).thenAnswer((_) async => cohorts);
      when(
        () => notebookApi.getProgram(program.id),
      ).thenAnswer((_) async => program);
      when(
        () => supervisionApi.getLinkRequests(any()),
      ).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getEditRequests(any()),
      ).thenAnswer((_) async => const []);
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: forbiddenResponses.stream,
        currentRole: () => currentRole,
      );
    });

    tearDown(() => forbiddenResponses.close());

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
  });
}
