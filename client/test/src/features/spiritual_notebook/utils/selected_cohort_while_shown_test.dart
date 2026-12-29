import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/selected_cohort_while_shown.dart';
import 'package:flutter_test/flutter_test.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group('selectedCohortWhileShown', () {
    const firstClass = CoreCohort(
      id: 'cohort-1',
      ref: 'class-1',
      name: 'فصل تالتة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const secondClass = CoreCohort(
      id: 'cohort-2',
      ref: 'class-2',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );

    SpiritualNotebookBootstrapState selecting(CoreCohort cohort) =>
        SpiritualNotebookBootstrapLoaded(
          cohorts: const [firstClass, secondClass],
          selectedCohort: cohort,
        );

    late MockSpiritualNotebookBootstrapCubit bootstrap;

    setUp(() {
      bootstrap = MockSpiritualNotebookBootstrapCubit();
    });

    test('gives the selected cohort as soon as it is listened to', () async {
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: selecting(firstClass),
      );

      final given = await bootstrap.selectedCohortWhileShown.toList();

      expect(given, [firstClass]);
    });

    test('a reload that keeps the cohort does not read it twice', () async {
      whenListen(
        bootstrap,
        Stream.value(selecting(firstClass)),
        initialState: selecting(firstClass),
      );

      final given = await bootstrap.selectedCohortWhileShown.toList();

      expect(given, [firstClass]);
    });

    test('picking another cohort while shown gives it', () async {
      whenListen(
        bootstrap,
        Stream.fromFuture(
          Future(() => selecting(secondClass)),
        ),
        initialState: selecting(firstClass),
      );

      final given = await bootstrap.selectedCohortWhileShown.toList();

      expect(given, [firstClass, secondClass]);
    });
  });
}
