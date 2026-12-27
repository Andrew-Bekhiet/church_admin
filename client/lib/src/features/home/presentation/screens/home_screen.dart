import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_app_bar.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/list_selection_host.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_appbar.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_body.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_bottom_navbar.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_drawer.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_fab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeCubit _homeCubit = HomeCubit.I;

  late final PageController _pageController = PageController(
    initialPage: _homeCubit.state.currentTabIndex,
  );

  late final AppLifecycleListener _appLifecycleListener;

  @override
  void initState() {
    super.initState();

    _appLifecycleListener = AppLifecycleListener(
      onStateChange: _homeCubit.recordLifecycle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _homeCubit,
      child: BlocListener<HomeCubit, HomeState>(
        listenWhen: (previous, current) =>
            previous.currentTabIndex != current.currentTabIndex,
        listener: (_, state) {
          if (_pageController.hasClients &&
              _pageController.page?.round() != state.currentTabIndex) {
            _pageController.animateToPage(
              state.currentTabIndex,
              duration: kTabScrollDuration,
              curve: Curves.easeInOutCirc,
            );
          }
        },
        child: ListSelectionHost(
          child: Scaffold(
            extendBodyBehindAppBar: true,
            drawer: const HomeDrawer(),
            appBar: SelectionAwareAppBar(
              child: HomeAppBar(pageController: _pageController),
            ),
            body: HomeBody(pageController: _pageController),
            floatingActionButton: HomeFAB(pageController: _pageController),
            bottomNavigationBar: HomeBottomNavBar(
              pageController: _pageController,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _appLifecycleListener.dispose();
    _pageController.dispose();

    super.dispose();
  }
}
