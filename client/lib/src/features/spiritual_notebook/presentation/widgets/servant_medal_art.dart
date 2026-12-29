import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/painters/servant_medal_art_painter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A medal's art: an earned one in its grade's colours, a locked one muted
/// under a lock, and the empty outline when no medal is earned yet.
class ServantMedalArt extends StatelessWidget {
  static const double _lockScale = 0.3;

  /// Null draws the empty outline.
  final Medal? medal;
  final double size;

  const ServantMedalArt({required this.medal, required this.size, super.key});

  @override
  Widget build(BuildContext context) {
    final notebookColors = SpiritualNotebookColors.of(context);

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: switch (medal) {
          EarnedMedal(:final grade) => CustomPaint(
            key: ServantMedalArtKeys.art,
            painter: ServantMedalArtPainter(
              colors: notebookColors.medalColorsOf(grade),
            ),
          ),
          LockedMedal() => CustomPaint(
            key: ServantMedalArtKeys.art,
            painter: ServantMedalArtPainter(
              colors: notebookColors.lockedMedal,
            ),
            child: Align(
              alignment: ServantMedalArtPainter.discAlignment,
              child: Icon(
                Symbols.lock,
                key: ServantMedalArtKeys.lock,
                size: size * _lockScale,
                color: ColorScheme.of(context).onSurfaceVariant,
              ),
            ),
          ),
          null => CustomPaint(
            key: ServantMedalArtKeys.art,
            painter: ServantMedalArtPainter(
              colors: notebookColors.noMedal,
              outlined: true,
            ),
          ),
        },
      ),
    );
  }
}

abstract final class ServantMedalArtKeys extends WidgetKeys {
  static const Key art = ValueKey((ServantMedalArtKeys, #art));
  static const Key lock = ValueKey((ServantMedalArtKeys, #lock));
}
