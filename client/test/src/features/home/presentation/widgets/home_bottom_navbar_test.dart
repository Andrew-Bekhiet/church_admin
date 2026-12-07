import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

void main() {
  testWidgets('the requests tab carries the count of waiting requests', (
    tester,
  ) async {
    final homeCubit = MockHomeCubit();
    final pageController = PageController();
    addTearDown(pageController.dispose);
    whenListen(
      homeCubit,
      const Stream<HomeState>.empty(),
      initialState: HomeState(
        mode: HomeMode.spiritualNotebook,
        tabs: HomeMode.spiritualNotebook.tabs,
        currentTabIndex: 0,
        listTypes: const {},
        hero: HomeHero.forSeason(null),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<HomeCubit>.value(
          value: homeCubit,
          child: Scaffold(
            bottomNavigationBar: HomeBottomNavBar(
              pageController: pageController,
              pendingRequestsCount: 3,
            ),
          ),
        ),
      ),
    );

    expect(
      tester
          .widget<Badge>(
            find.byKey(
              HomeBottomNavBarIconKeys.selfFor(HomeTab.servantRequests),
            ),
          )
          .isLabelVisible,
      isTrue,
    );
  });
}
