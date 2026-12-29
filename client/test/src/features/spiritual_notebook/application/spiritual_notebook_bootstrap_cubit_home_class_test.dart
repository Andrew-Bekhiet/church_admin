import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/notebook_entry_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  const firstClass = ServantRequestsFixtures.firstClass;
  const secondClass = ServantRequestsFixtures.secondClass;
  const servants = CoreCohort(
    id: 'servants-1',
    ref: 'srv:servants-1',
    name: 'خدام إعدادي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );

  late SpiritualNotebookBootstrapCubit cubit;
  late List<CoreCohort> cohorts;

  setUp(() {
    cohorts = const [firstClass, secondClass, servants];
    final supervisionApi = MockCoreSupervisionApi();
    final notebookApi = MockCoreNotebookApi();
    when(notebookApi.getProfiles).thenAnswer((_) async => const []);
    when(
      supervisionApi.getCohorts,
    ).thenAnswer((_) async => cohorts);
    cubit = SpiritualNotebookBootstrapCubit(
      notebookApi: notebookApi,
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => CoreUserRole.none,
    );
  });

  group('The class of a servant once the servants are selected', () {
    blocTest(
      'is selected again when the servants cohort goes away',
      build: () => cubit,
      act: (cubit) async {
        await cubit.load();
        cubit
          ..selectCohort(secondClass)
          ..selectCohort(servants);
        cohorts = const [firstClass, secondClass];
        await cubit.load(force: true);
      },
      verify: (cubit) => expect(cubit.state.selectedCohort, secondClass),
    );

    for (final (name, then, shown)
        in <
          (
            String,
            Future<void> Function(SpiritualNotebookBootstrapCubit),
            CoreCohort,
          )
        >[
          ('stays the one selected before', (_) async {}, secondClass),
          (
            'stays it after the cohorts load again',
            (cubit) => cubit.load(force: true),
            secondClass,
          ),
          (
            'gives way to the class picked next',
            (cubit) async => cubit.selectCohort(firstClass),
            firstClass,
          ),
        ]) {
      blocTest(
        name,
        build: () => cubit,
        act: (cubit) async {
          await cubit.load();
          cubit
            ..selectCohort(secondClass)
            ..selectCohort(servants);
          await then(cubit);
        },
        verify: (cubit) => expect(cubit.state.myClass, shown),
      );
    }
  });
}
