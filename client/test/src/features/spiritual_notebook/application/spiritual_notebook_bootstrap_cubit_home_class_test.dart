import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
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

  setUp(() {
    final supervisionApi = MockCoreSupervisionApi();
    final notebookApi = MockCoreNotebookApi();
    when(notebookApi.getProfiles).thenAnswer((_) async => const []);
    when(
      supervisionApi.getCohorts,
    ).thenAnswer((_) async => const [firstClass, secondClass, servants]);
    cubit = SpiritualNotebookBootstrapCubit(
      notebookApi: notebookApi,
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => CoreUserRole.none,
    );
  });

  group('The class of a servant once the servants are selected', () {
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
