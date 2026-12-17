import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('SpiritualNotebookBootstrapCubit', () {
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
    const viewerOfEveryClass = CoreUserRole(
      isPriest: false,
      churchWide: {CoreServantPermission.view},
      byCohortRef: {},
    );

    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late StreamController<CoreForbiddenException> forbiddenResponses;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      forbiddenResponses = StreamController.broadcast();
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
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
        currentRole: () => viewerOfEveryClass,
      );
    });

    tearDown(() => forbiddenResponses.close());

    group('a cohort the Core has deleted', () {
      final deletedFirstClass = CoreCohort(
        id: firstClass.id,
        ref: firstClass.ref,
        name: firstClass.name,
        kind: firstClass.kind,
        deleted: true,
      );
      final deletedServantsCohort = CoreCohort(
        id: servantsCohort.id,
        ref: servantsCohort.ref,
        name: servantsCohort.name,
        kind: servantsCohort.kind,
        deleted: true,
      );
      final firstClassDeleted = [
        servantsCohort,
        deletedFirstClass,
        secondClass,
      ];

      blocTest<
        SpiritualNotebookBootstrapCubit,
        SpiritualNotebookBootstrapState
      >(
        'is passed over when loading selects the first class',
        setUp: () => when(
          () => supervisionApi.getCohorts(),
        ).thenAnswer((_) async => firstClassDeleted),
        build: () => bootstrapCubit,
        act: (cubit) => cubit.load(),
        verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
      );

      blocTest<
        SpiritualNotebookBootstrapCubit,
        SpiritualNotebookBootstrapState
      >(
        'is left for the first class when it was the one selected',
        setUp: () => when(
          () => supervisionApi.getCohorts(),
        ).thenAnswer((_) async => firstClassDeleted),
        build: () => bootstrapCubit,
        seed: () => const SpiritualNotebookBootstrapLoaded(
          cohorts: cohorts,
          selectedCohort: firstClass,
        ),
        act: (cubit) => cubit.load(force: true),
        verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
      );

      blocTest<
        SpiritualNotebookBootstrapCubit,
        SpiritualNotebookBootstrapState
      >(
        'is never selected, even when every cohort is deleted',
        setUp: () => when(
          () => supervisionApi.getCohorts(),
        ).thenAnswer((_) async => [deletedServantsCohort, deletedFirstClass]),
        build: () => bootstrapCubit,
        act: (cubit) => cubit.load(),
        verify: (cubit) => expect(cubit.state.selectedCohort, isNull),
      );
    });
  });
}
