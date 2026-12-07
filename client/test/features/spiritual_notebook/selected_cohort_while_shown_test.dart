import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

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

    HomeState showing(HomeTab tab) => HomeState(
      mode: HomeMode.spiritualNotebook,
      tabs: HomeMode.spiritualNotebook.tabs,
      currentTabIndex: HomeMode.spiritualNotebook.tabs.indexOf(tab),
      listTypes: const {},
      hero: HomeHero.forSeason(null),
    );

    SpiritualNotebookBootstrapState selecting(CoreCohort cohort) =>
        SpiritualNotebookBootstrapLoaded(
          cohorts: const [firstClass, secondClass],
          selectedCohort: cohort,
        );

    late MockHomeCubit home;
    late MockSpiritualNotebookBootstrapCubit bootstrap;

    setUp(() {
      home = MockHomeCubit();
      bootstrap = MockSpiritualNotebookBootstrapCubit();
    });

    test('gives the cohort only once its tab is shown', () async {
      whenListen(
        home,
        Stream.value(showing(HomeTab.servantClass)),
        initialState: showing(HomeTab.summary),
      );
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: selecting(firstClass),
      );

      final given = await bootstrap
          .selectedCohortWhileShown(home, HomeTab.servantClass)
          .toList();

      expect(given, [firstClass]);
    });

    test('showing the tab again does not read the same cohort twice', () async {
      whenListen(
        home,
        Stream.fromIterable([
          showing(HomeTab.summary),
          showing(HomeTab.servantClass),
        ]),
        initialState: showing(HomeTab.servantClass),
      );
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: selecting(firstClass),
      );

      final given = await bootstrap
          .selectedCohortWhileShown(home, HomeTab.servantClass)
          .toList();

      expect(given, [firstClass]);
    });

    test('picking another cohort while shown gives it', () async {
      whenListen(
        home,
        const Stream<HomeState>.empty(),
        initialState: showing(HomeTab.servantClass),
      );
      whenListen(
        bootstrap,
        Stream.fromFuture(
          Future(() => selecting(secondClass)),
        ),
        initialState: selecting(firstClass),
      );

      final given = await bootstrap
          .selectedCohortWhileShown(home, HomeTab.servantClass)
          .toList();

      expect(given, [firstClass, secondClass]);
    });
  });
}
