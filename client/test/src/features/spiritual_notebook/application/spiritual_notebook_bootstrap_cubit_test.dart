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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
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
    final firstLink = LinkRequest.fromJson(const {'id': 'link-1'});
    final secondLink = LinkRequest.fromJson(const {'id': 'link-2'});
    final editRequest = EditRequest.fromJson(const {'id': 'edit-1'});
    const viewerOfEveryClass = CoreUserRole(
      isPriest: false,
      churchWide: {CoreServantPermission.view},
      byCohortRef: {},
    );
    const servantsLeader = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {CoreServantPermission.followServants},
      },
    );

    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late StreamController<CoreForbiddenException> forbiddenResponses;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;
    late Completer<List<CoreProfile>> profilesReply;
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
      'the bell counts the join and edit requests waiting in all his classes '
      'once loaded',
      setUp: () {
        when(
          () => supervisionApi.getLinkRequests(firstClass.id),
        ).thenAnswer((_) async => [firstLink, secondLink]);
        when(
          () => supervisionApi.getEditRequests(secondClass.id),
        ).thenAnswer((_) async => [editRequest]);
      },
      build: () => bootstrapCubit,
      act: (cubit) async {
        await cubit.load();
        await pumpEventQueue();
      },
      verify: (cubit) => expect(cubit.state.pendingRequestsCount, 3),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'the bell reads a class through the service that lists it, not on its '
      'own',
      setUp: () {
        const service = CoreCohort(
          id: 'cohort-service-1',
          ref: 'svc:service-1',
          name: 'خدمة إعدادي',
          kind: CoreCohortKind.service,
          deleted: false,
        );
        const classOfService = CoreCohort(
          id: 'cohort-class-3',
          ref: 'class-3',
          name: 'فصل تالتة إعدادي',
          kind: CoreCohortKind.classCohort,
          parentRef: 'svc:service-1',
          deleted: false,
        );
        when(
          () => supervisionApi.getCohorts(),
        ).thenAnswer((_) async => const [service, classOfService]);
        when(
          () => supervisionApi.getLinkRequests(service.id),
        ).thenAnswer((_) async => [firstLink]);
        when(
          () => supervisionApi.getEditRequests(service.id),
        ).thenAnswer((_) async => [editRequest]);
        when(
          () => supervisionApi.getLinkRequests(classOfService.id),
        ).thenThrow(networkFailure);
      },
      build: () => bootstrapCubit,
      act: (cubit) async {
        await cubit.load();
        await pumpEventQueue();
      },
      verify: (cubit) => expect(cubit.state.pendingRequestsCount, 2),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a library that answered it is off for him stays hidden across a reload',
      build: () => bootstrapCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.hideLibrary();
        await cubit.load(force: true);
      },
      verify: (cubit) => expect(cubit.state.isLibraryReportedOff, isTrue),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'the classes he reviews are those he may view, without the servants '
      'cohort',
      build: () => bootstrapCubit,
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(cubit.requestCohorts, [firstClass, secondClass]),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'the bell does not count requests of a class the user may not view',
      setUp: () {
        currentRole = servantsLeader;
        when(
          () => supervisionApi.getLinkRequests(firstClass.id),
        ).thenAnswer((_) async => [firstLink, secondLink]);
      },
      build: () => bootstrapCubit,
      act: (cubit) async {
        await cubit.load();
        await pumpEventQueue();
      },
      verify: (cubit) => expect(cubit.state.pendingRequestsCount, 0),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'link requests that keep answering 403 reload the cohorts only once',
      setUp: () => when(() => supervisionApi.getLinkRequests(any())).thenAnswer(
        (_) async {
          const forbidden = CoreForbiddenException(message: 'No view');
          forbiddenResponses.add(forbidden);
          throw forbidden;
        },
      ),
      build: () => bootstrapCubit,
      act: (cubit) async {
        await cubit.load();
        await pumpEventQueue();
      },
      expect: () => [
        isA<SpiritualNotebookBootstrapLoading>(),
        isA<SpiritualNotebookBootstrapLoaded>(),
        isA<SpiritualNotebookBootstrapReloading>(),
        isA<SpiritualNotebookBootstrapLoaded>(),
      ],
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
        currentRole: () => currentRole,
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

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a push for a class selects it by the Core id, loading the cohorts first',
      build: () => bootstrapCubit,
      act: (cubit) => cubit.loadAndSelectCohortByCoreId(secondClass.id),
      verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a push for a class he was just given reads his cohorts again first',
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(cohorts: [firstClass]),
      act: (cubit) => cubit.loadAndSelectCohortByCoreId(secondClass.id),
      verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'picking another class selects it',
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(
        cohorts: cohorts,
        selectedCohort: firstClass,
      ),
      act: (cubit) => cubit.selectCohort(secondClass),
      verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
    );
  });
}
