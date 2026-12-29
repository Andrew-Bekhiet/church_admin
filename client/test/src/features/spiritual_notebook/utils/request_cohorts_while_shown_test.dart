import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/request_cohorts_while_shown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group('requestCohortsWhileShown', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;

    late MockSpiritualNotebookBootstrapCubit bootstrap;

    setUp(() {
      bootstrap = MockSpiritualNotebookBootstrapCubit();
      when(
        () => bootstrap.requestCohorts,
      ).thenAnswer((_) => bootstrap.state.cohorts);
    });

    test('gives nothing until his cohorts are loaded', () async {
      whenListen(
        bootstrap,
        Stream.value(const SpiritualNotebookBootstrapLoading()),
        initialState: const SpiritualNotebookBootstrapInitial(),
      );

      expect(await bootstrap.requestCohortsWhileShown.toList(), isEmpty);
    });

    test('gives his classes again only when they change', () async {
      whenListen(
        bootstrap,
        Stream.fromIterable([
          SpiritualNotebookBootstrapReloading.of(
            const SpiritualNotebookBootstrapLoaded(cohorts: [firstClass]),
          ),
          const SpiritualNotebookBootstrapLoaded(cohorts: [firstClass]),
          const SpiritualNotebookBootstrapLoaded(
            cohorts: [firstClass, secondClass],
          ),
        ]),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [firstClass],
        ),
      );

      expect(await bootstrap.requestCohortsWhileShown.toList(), [
        [firstClass],
        [firstClass, secondClass],
      ]);
    });
  });
}
