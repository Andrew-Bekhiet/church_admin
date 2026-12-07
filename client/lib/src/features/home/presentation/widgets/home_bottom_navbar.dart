import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeBottomNavBar extends StatelessWidget {
  final PageController pageController;

  /// Shown on the spiritual notebook's «الطلبات» tab.
  final int pendingRequestsCount;

  const HomeBottomNavBar({
    required this.pageController,
    this.pendingRequestsCount = 0,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SessionReplayUnmask(
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            previous.currentTabIndex != current.currentTabIndex ||
            !listEquals(previous.tabs, current.tabs),
        builder: (context, homeState) {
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
                  icon: HomeBottomNavBarIcon(
                    tab: tab,
                    badgeCount: _badgeCountOf(tab),
                  ),
                  selectedIcon: HomeBottomNavBarIcon(
                    tab: tab,
                    badgeCount: _badgeCountOf(tab),
                    isSelected: true,
                  ),
                  label: tab.label,
                ),
            ],
          );
        },
      ),
    );
  }

  int _badgeCountOf(HomeTab tab) =>
      tab == HomeTab.servantRequests ? pendingRequestsCount : 0;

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
