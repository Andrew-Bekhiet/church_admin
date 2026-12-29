import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_class_figures_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_class_figures_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantClassFiguresCubit', () {
    const firstClass = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const secondClass = CoreCohort(
      id: 'cohort-2',
      ref: 'cls:class-2',
      name: 'فصل خامسة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    final firstSummary = CohortSummary(
      cohortId: firstClass.id,
      day: '2026-12-01',
      items: const [],
    );
    final secondSummary = CohortSummary(
      cohortId: secondClass.id,
      day: '2026-12-01',
      items: const [],
    );
    const offline = CoreNetworkException(message: 'Offline');

    late MockCoreSupervisionApi supervisionApi;
    late StreamController<CoreCohort> classes;

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      classes = StreamController.broadcast();
      when(
        () => supervisionApi.getCohortSummary(firstClass.id),
      ).thenAnswer((_) async => firstSummary);
      when(
        () => supervisionApi.getCohortSummary(secondClass.id),
      ).thenAnswer((_) async => secondSummary);
    });

    tearDown(() => classes.close());

    blocTest<ServantClassFiguresCubit, ServantClassFiguresState>(
      'each class he is shown in turn reads how that class did today',
      build: () => ServantClassFiguresCubit(
        supervisionApi: supervisionApi,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      ),
      act: (cubit) async {
        cubit.followClasses(classes.stream);
        classes.add(firstClass);
        await pumpEventQueue();
        classes.add(secondClass);
        await pumpEventQueue();
      },
      expect: () => [
        const ServantClassFiguresLoading(),
        ServantClassFiguresLoaded(firstSummary),
        const ServantClassFiguresLoading(),
        ServantClassFiguresLoaded(secondSummary),
      ],
    );

    blocTest<ServantClassFiguresCubit, ServantClassFiguresState>(
      "moving to another class drops the previous class's figures while the "
      'new ones load',
      setUp: () => when(
        () => supervisionApi.getCohortSummary(secondClass.id),
      ).thenAnswer((_) => Completer<CohortSummary>().future),
      build: () => ServantClassFiguresCubit(
        supervisionApi: supervisionApi,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      ),
      act: (cubit) async {
        cubit.followClasses(classes.stream);
        classes.add(firstClass);
        await pumpEventQueue();
        classes.add(secondClass);
        await pumpEventQueue();
      },
      expect: () => [
        const ServantClassFiguresLoading(),
        ServantClassFiguresLoaded(firstSummary),
        const ServantClassFiguresLoading(),
      ],
    );

    blocTest<ServantClassFiguresCubit, ServantClassFiguresState>(
      "a class whose figures fail to load keeps none of the previous class's",
      setUp: () => when(
        () => supervisionApi.getCohortSummary(secondClass.id),
      ).thenThrow(offline),
      build: () => ServantClassFiguresCubit(
        supervisionApi: supervisionApi,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      ),
      act: (cubit) async {
        cubit.followClasses(classes.stream);
        classes.add(firstClass);
        await pumpEventQueue();
        classes.add(secondClass);
        await pumpEventQueue();
      },
      expect: () => [
        const ServantClassFiguresLoading(),
        ServantClassFiguresLoaded(firstSummary),
        const ServantClassFiguresLoading(),
        const ServantClassFiguresLoadFailed(offline),
      ],
    );

    late Completer<CohortSummary> slowFirstSummary;

    blocTest<ServantClassFiguresCubit, ServantClassFiguresState>(
      "the previous class's late answer never replaces the new class's "
      'figures',
      setUp: () {
        slowFirstSummary = Completer();
        when(
          () => supervisionApi.getCohortSummary(firstClass.id),
        ).thenAnswer((_) => slowFirstSummary.future);
      },
      build: () => ServantClassFiguresCubit(
        supervisionApi: supervisionApi,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      ),
      act: (cubit) async {
        cubit.followClasses(classes.stream);
        classes.add(firstClass);
        await pumpEventQueue();
        classes.add(secondClass);
        await pumpEventQueue();
        slowFirstSummary.complete(firstSummary);
        await pumpEventQueue();
      },
      expect: () => [
        const ServantClassFiguresLoading(),
        ServantClassFiguresLoaded(secondSummary),
      ],
    );
  });
}
