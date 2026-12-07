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
      role: 'servant',
      features: {'library', 'notebook'},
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
    final program = ProgramCatalog.fromJson(const {
      'id': 'program-servant',
      'stage': 'servant',
      'skin': 'skin_servant',
      'version': 1,
      'version_id': 'v1',
    });
    final linkRequest = LinkRequest.fromJson(const {'id': 'link-1'});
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
      expect: () => [
        const SpiritualNotebookBootstrapLoading(),
        SpiritualNotebookBootstrapLoaded(
          profile: profile,
          cohorts: cohorts,
          selectedCohort: firstClass,
          program: program,
        ),
      ],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'the badge counts the link requests waiting in the selected class once '
      'loaded',
      setUp: () => when(
        () => supervisionApi.getLinkRequests(firstClass.id),
      ).thenAnswer((_) async => [linkRequest, linkRequest]),
      build: () => bootstrapCubit,
      act: (cubit) => cubit.load(),
      skip: 2,
      expect: () => [
        isA<SpiritualNotebookBootstrapLoaded>().having(
          (state) => state.pendingRequestsCount,
          'pendingRequestsCount',
          2,
        ),
      ],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'the badge does not count requests of a class the user may not view',
      setUp: () {
        currentRole = servantsLeader;
        when(
          () => supervisionApi.getLinkRequests(firstClass.id),
        ).thenAnswer((_) async => [linkRequest, linkRequest]);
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
      verify: (_) => verify(() => supervisionApi.getCohorts()).called(2),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'selecting another class counts its pending requests without opening the requests tab',
      setUp: () => when(
        () => supervisionApi.getLinkRequests(secondClass.id),
      ).thenAnswer((_) async => [linkRequest, linkRequest]),
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(
        cohorts: cohorts,
        selectedCohort: firstClass,
        pendingRequestsCount: 5,
      ),
      act: (cubit) => cubit.selectCohort(secondClass),
      expect: () => const [
        SpiritualNotebookBootstrapLoaded(
          cohorts: cohorts,
          selectedCohort: secondClass,
        ),
        SpiritualNotebookBootstrapLoaded(
          cohorts: cohorts,
          selectedCohort: secondClass,
          pendingRequestsCount: 2,
        ),
      ],
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a first load that fails shows why',
      setUp: () => when(
        () => supervisionApi.getCohorts(),
      ).thenThrow(networkFailure),
      build: () => bootstrapCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        const SpiritualNotebookBootstrapLoading(),
        SpiritualNotebookBootstrapFailed(
          errorMessage: networkFailure.userMessage,
        ),
      ],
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
      seed: () => SpiritualNotebookBootstrapLoaded(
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
      'a push for a class selects it by the Core id, loading the cohorts first',
      build: () => bootstrapCubit,
      act: (cubit) => cubit.selectCohortByCoreId(secondClass.id),
      verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
    );

    blocTest<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
      'a feature the Core reports off hides its tab',
      build: () => bootstrapCubit,
      seed: () => const SpiritualNotebookBootstrapLoaded(cohorts: cohorts),
      act: (cubit) => cubit.hideTabOfDisabledFeature(HomeTab.servantLibrary),
      verify: (cubit) =>
          expect(cubit.state.disabledTabs, {HomeTab.servantLibrary}),
    );

    test('a profile without the notebook feature hides the notebook tab', () {
      const state = SpiritualNotebookBootstrapLoaded(
        cohorts: cohorts,
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'خادم تجريبي',
          role: 'servant',
          features: {'library'},
          pinProtected: false,
        ),
      );

      expect(state.disabledTabs, {HomeTab.servantNotebook});
    });
  });
}
