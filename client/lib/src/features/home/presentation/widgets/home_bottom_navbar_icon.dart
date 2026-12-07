import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class HomeBottomNavBarIcon extends StatelessWidget {
  final HomeTab tab;
  final int badgeCount;
  final bool isSelected;

  const HomeBottomNavBarIcon({
    required this.tab,
    this.badgeCount = 0,
    this.isSelected = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Badge.count(
      key: HomeBottomNavBarIconKeys.selfFor(tab),
      count: badgeCount,
      isLabelVisible: badgeCount > 0,
      child: Icon(tab.icon, fill: isSelected ? 1 : null),
    );
  }
}

abstract final class HomeBottomNavBarIconKeys extends WidgetKeys {
  static Key selfFor(HomeTab tab) =>
      ValueKey((HomeBottomNavBarIconKeys, #selfFor, tab));
}
