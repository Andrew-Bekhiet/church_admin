import 'package:church_admin/src/core/widgets/animated_fab.dart';
import 'package:material_ui/material_ui.dart';

class SwitchingFAB extends StatelessWidget {
  final Listenable animation;
  final List<Widget?> icons;
  final void Function(int) onTap;
  final int Function() getIndex;
  final double Function() getOffset;
  const SwitchingFAB({
    required this.animation,
    required this.getIndex,
    required this.getOffset,
    required this.icons,
    required this.onTap,
    super.key,
  });

  SwitchingFAB.fromTabController({
    required TabController tabController,
    required this.icons,
    required this.onTap,
    super.key,
  }) : animation =
           tabController.animation ??
           AlwaysStoppedAnimation(tabController.index.toDouble()),
       getIndex = (() => tabController.index),
       getOffset = (() => tabController.offset);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) {
        final double offset = getOffset();
        final int currentIndex = getIndex();

        final int newIndex = getNewIndex(offset, currentIndex);

        return AnimatedFAB(
          offset: offset,
          newFAB: icons[newIndex] != null
              ? FloatingActionButton(
                  onPressed: () => onTap(newIndex),
                  child: icons[newIndex],
                )
              : null,
          oldFAB: icons[currentIndex] != null
              ? FloatingActionButton(
                  heroTag: null,
                  onPressed: () => onTap(currentIndex),
                  child: icons[currentIndex],
                )
              : null,
        );
      },
    );
  }

  int getNewIndex(double offset, int currentIndex) {
    return offset.isNegative
        ? (currentIndex + offset).floor()
        : (currentIndex + offset).ceil();
  }
}
