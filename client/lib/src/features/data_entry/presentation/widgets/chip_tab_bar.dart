import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class ChipTabBar extends StatelessWidget {
  final List<({String label, IconData icon})> tabs;

  const ChipTabBar({
    required this.tabs,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tabController = DefaultTabController.of(context);
    final tabAnimation =
        tabController.animation ??
        AlwaysStoppedAnimation(tabController.index.toDouble());
    final theme = Theme.of(context);

    final chipSide = WidgetStateBorderSide.resolveWith(
      (states) =>
          states.contains(
            WidgetState.selected,
          )
          ? BorderSide(color: theme.colorScheme.primaryContainer)
          : BorderSide.none,
    );

    return SessionReplayUnmask(
      child: AnimatedBuilder(
        animation: tabAnimation,
        builder: (_, _) {
          final isScrollable = tabs.length > 2;

          final row = Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            spacing: 3,
            children: [
              if (isScrollable) const SizedBox(width: 4),
              ...tabs.mapIndexed(
                (i, tab) {
                  final selected = tabAnimation.value.round() == i;

                  return ChoiceChip(
                    key: ChipTabBarKeys.tab(i),
                    selected: selected,
                    onSelected: (_) => tabController.animateTo(i),
                    showCheckmark: false,
                    side: chipSide,
                    label: Text(tab.label),
                    avatar: Icon(
                      tab.icon,
                      color: selected ? theme.colorScheme.onPrimary : null,
                    ),
                  );
                },
              ),
              if (isScrollable) const SizedBox(width: 4),
            ],
          );

          return isScrollable
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: row,
                )
              : row;
        },
      ),
    );
  }
}

abstract final class ChipTabBarKeys extends WidgetKeys {
  static Key tab(int index) => ValueKey((ChipTabBarKeys, #tab, index));
}
