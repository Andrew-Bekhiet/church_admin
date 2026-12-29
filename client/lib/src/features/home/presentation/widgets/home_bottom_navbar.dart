import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeBottomNavBar extends StatelessWidget {
  final PageController pageController;

  const HomeBottomNavBar({required this.pageController, super.key});

  @override
  Widget build(BuildContext context) {
    return SessionReplayUnmask(
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            previous.currentTabIndex != current.currentTabIndex ||
            !listEquals(previous.tabs, current.tabs),
        builder: (_, homeState) {
          return NavigationBar(
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            selectedIndex: homeState.currentTabIndex,
            onDestinationSelected: (index) {
              _maybeTrackTabTap(homeState, index);
              pageController.animateToPage(
                index,
                duration: kTabScrollDuration,
                curve: Curves.easeInOutCirc,
              );
            },
            destinations: [
              for (final tab in homeState.tabs)
                NavigationDestination(
                  key: HomeBottomNavBarKeys.destinationFor(tab),
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.icon, fill: 1),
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

abstract final class HomeBottomNavBarKeys extends WidgetKeys {
  static Key destinationFor(HomeTab tab) =>
      ValueKey((HomeBottomNavBarKeys, #destinationFor, tab.name));
}
