import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/chip_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

class ChipTabBarPersistentHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  static const double _collapsedHeightReduction = 6;
  static const double _expandedHeightFactor = 1.2;

  final Widget? filtersWidget;
  final ViewableObjectService viewableObjectService;
  final List<({String label, IconData icon})> tabs;

  @override
  double get minExtent => kToolbarHeight - _collapsedHeightReduction;

  @override
  double get maxExtent => kToolbarHeight * _expandedHeightFactor;

  ChipTabBarPersistentHeaderDelegate({
    required this.tabs,
    this.filtersWidget,
    ViewableObjectService? viewableObjectService,
  }) : viewableObjectService = viewableObjectService ?? ViewableObjectService.I;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final filtersWidget = this.filtersWidget;

    return Material(
      surfaceTintColor: theme.colorScheme.surfaceTint,
      elevation: overlapsContent
          ? theme.appBarTheme.scrolledUnderElevation ?? 4
          : 0,
      color: theme.scaffoldBackgroundColor,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: filtersWidget != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerEnd,
                          end: AlignmentDirectional.centerStart,
                          colors: [
                            theme.scaffoldBackgroundColor,
                            theme.scaffoldBackgroundColor.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.12],
                        ),
                      ),
                      position: DecorationPosition.foreground,
                      child: ChipTabBar(tabs: tabs),
                    ),
                  ),
                  filtersWidget,
                ],
              )
            : ChipTabBar(tabs: tabs),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate is! ChipTabBarPersistentHeaderDelegate ||
        oldDelegate.tabs != tabs;
  }
}
