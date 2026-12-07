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
                  icon: HomeBottomNavBarIcon(tab: tab),
                  selectedIcon: HomeBottomNavBarIcon(
                    tab: tab,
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

  void _maybeTrackTabTap(HomeState homeState, int index) {
    if (index == homeState.currentTabIndex) return;

    AnalyticsService.I.track(
      HomeTabSelect(homeState.tabs[index], method: HomeTabSelectMethod.tap),
    );
  }
}

class HomeBottomNavBarIcon extends StatelessWidget {
  final HomeTab tab;
  final bool isSelected;

  const HomeBottomNavBarIcon({
    required this.tab,
    this.isSelected = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Icon(tab.icon, fill: isSelected ? 1 : null);
    final showsPendingRequestsBadge = tab == HomeTab.servantRequests;

    return showsPendingRequestsBadge ? PendingRequestsBadge(child: icon) : icon;
  }
}

abstract final class HomeBottomNavBarKeys {
  static Key destinationFor(HomeTab tab) =>
      ValueKey('Home Bottom NavBar ${tab.name} Destination Key');
}
