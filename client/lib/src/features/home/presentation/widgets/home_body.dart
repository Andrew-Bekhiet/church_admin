import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/home/presentation/screens/home_screen_summary.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_list_page.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/services_hierarchy_list.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class HomeBody extends StatefulWidget {
  final PageController pageController;

  const HomeBody({required this.pageController, super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  int? _pageWhereUserDragBegan;

  @override
  Widget build(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          !listEquals(previous.tabs, current.tabs) ||
          previous.listTypes != current.listTypes,
      builder: (_, homeState) {
        final tabs = homeState.tabs;

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            _maybeTrackSwipedTab(notification, tabs);

            return false;
          },
          child: PageView.builder(
            controller: widget.pageController,
            itemCount: tabs.length,
            allowImplicitScrolling: true,
            padEnds: false,
            onPageChanged: homeCubit.selectTab,
            itemBuilder: (_, i) {
              final tab = tabs[i];
              final pageKey = PageStorageKey('Home => ${tab.entity} Page');

              final page = switch ((tab, homeCubit.listControllerFor(tab))) {
                (HomeTab.summary, _) => const HomeScreenSummary(),
                (
                  HomeTab.services,
                  final ViewableObjectListController<Service> controller,
                ) =>
                  ServicesHierarchyList(
                    key: pageKey,
                    type: homeState.listTypeOf(tab),
                    listController: controller,
                    serviceTrailingBuilder:
                        (
                          _,
                          s, {
                          onLongPress,
                          onTap,
                          subtitle,
                          trailing,
                        }) => IconButton(
                          onPressed: onTap != null ? () => onTap(s) : null,
                          icon: const Icon(Symbols.info),
                        ),
                  ),
                (
                  HomeTab.areas,
                  final ViewableObjectListController<Area> controller,
                ) =>
                  ViewableObjectList(
                    key: pageKey,
                    objectsController: controller,
                    viewableObjectWidgetConfig:
                        const ViewableObjectWidgetConfig(
                          forceShowSecondLine: false,
                        ),
                  ),
                (_, final ViewableObjectListController controller) =>
                  ViewableObjectList(
                    key: pageKey,
                    objectsController: controller,
                  ),
                _ => const SizedBox.shrink(),
              };

              if (tab == HomeTab.summary) return page;

              return SafeArea(
                left: false,
                right: false,
                bottom: false,
                child: HomeListPage(tab: tab, child: page),
              );
            },
          ),
        );
      },
    );
  }

  void _maybeTrackSwipedTab(
    ScrollNotification notification,
    List<HomeTab> tabs,
  ) {
    if (notification.depth != 0) return;

    if (notification.metrics case PageMetrics(:final page?)) {
      final currentPage = page.round();

      switch (notification) {
        case ScrollStartNotification(dragDetails: != null):
          _pageWhereUserDragBegan = currentPage;

        case ScrollEndNotification():
          final pageWhereDragBegan = _pageWhereUserDragBegan;
          _pageWhereUserDragBegan = null;

          if (pageWhereDragBegan != null && pageWhereDragBegan != currentPage) {
            AnalyticsService.I.track(
              HomeTabSelect(
                tabs[currentPage],
                method: HomeTabSelectMethod.swipe,
              ),
            );
          }

        default:
      }
    }
  }
}
