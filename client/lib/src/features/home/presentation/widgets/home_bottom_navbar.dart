import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeBottomNavBar extends StatelessWidget {
  final PageController pageController;

  const HomeBottomNavBar({required this.pageController, super.key});

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SessionReplayUnmask(
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            previous.currentTabIndex != current.currentTabIndex ||
            previous.mode != current.mode ||
            !listEquals(previous.tabs, current.tabs),
        builder: (context, homeState) {
          final isSpiritualNotebook =
              homeState.mode == HomeMode.spiritualNotebook;

          return NavigationBar(
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            selectedIndex: homeState.currentTabIndex,
            onDestinationSelected: (index) {
              _maybeTrackTabTap(homeState, index);
              if (disableAnimations) {
                pageController.jumpToPage(index);
              } else {
                pageController.animateToPage(
                  index,
                  duration: kTabScrollDuration,
                  curve: Curves.easeInOutCirc,
                );
              }
            },
            destinations: [
              for (final tab in homeState.tabs)
                NavigationDestination(
                  key: HomeBottomNavBarKeys.destinationFor(tab),
                  icon: isSpiritualNotebook && tab == HomeTab.servantRequests
                      ? BlocSelector<
                          SpiritualNotebookBootstrapCubit,
                          SpiritualNotebookBootstrapState,
                          int
                        >(
                          bloc: _resolveBootstrapCubit(context),
                          selector: (state) => state.pendingRequestsCount,
                          builder: (context, count) => Badge.count(
                            count: count,
                            isLabelVisible: count > 0,
                            child: Icon(tab.icon),
                          ),
                        )
                      : Icon(tab.icon),
                  selectedIcon:
                      isSpiritualNotebook && tab == HomeTab.servantRequests
                      ? BlocSelector<
                          SpiritualNotebookBootstrapCubit,
                          SpiritualNotebookBootstrapState,
                          int
                        >(
                          bloc: _resolveBootstrapCubit(context),
                          selector: (state) => state.pendingRequestsCount,
                          builder: (context, count) => Badge.count(
                            count: count,
                            isLabelVisible: count > 0,
                            child: Icon(tab.icon, fill: 1),
                          ),
                        )
                      : Icon(tab.icon, fill: 1),
                  label: tab.label,
                ),
            ],
          );
        },
      ),
    );
  }

  SpiritualNotebookBootstrapCubit _resolveBootstrapCubit(BuildContext context) {
    try {
      return context.read<SpiritualNotebookBootstrapCubit>();
    } on ProviderNotFoundException {
      return SpiritualNotebookBootstrapCubit.I;
    }
  }

  void _maybeTrackTabTap(HomeState homeState, int index) {
    if (index == homeState.currentTabIndex) return;

    AnalyticsService.I.track(
      HomeTabSelect(homeState.tabs[index], method: HomeTabSelectMethod.tap),
    );
  }
}

abstract final class HomeBottomNavBarKeys {
  static Key destinationFor(HomeTab tab) =>
      ValueKey('Home Bottom NavBar ${tab.name} Destination Key');
}
