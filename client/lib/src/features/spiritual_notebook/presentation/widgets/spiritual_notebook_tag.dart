import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_ui/material_ui.dart';

class SpiritualNotebookTag extends StatelessWidget {
  static const double _pillSidePadding = 10;

  static String _betaIn(Translations texts) => texts.notebook.tag.beta;

  static String _comingSoonIn(Translations texts) =>
      texts.notebook.tag.comingSoon;

  final String Function(Translations texts) labelIn;

  final IconData? icon;
  final SpiritualNotebookTagTone tone;
  final OutlinedBorder shape;
  final double sidePadding;

  /// Null wraps as far as the label needs.
  final int? maxLines;

  const SpiritualNotebookTag({
    required this.labelIn,
    required this.tone,
    required this.shape,
    required this.sidePadding,
    required this.maxLines,
    this.icon,
    super.key,
  });

  const SpiritualNotebookTag.beta({super.key})
    : labelIn = _betaIn,
      icon = null,
      tone = SpiritualNotebookTagTone.primary,
      shape = const StadiumBorder(),
      sidePadding = _pillSidePadding,
      maxLines = 1;

  const SpiritualNotebookTag.comingSoon({super.key})
    : labelIn = _comingSoonIn,
      icon = null,
      tone = SpiritualNotebookTagTone.outlinedNeutral,
      shape = const StadiumBorder(),
      sidePadding = _pillSidePadding,
      maxLines = 1;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final (background, foreground, borderSide) = switch (tone) {
      SpiritualNotebookTagTone.primary => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        BorderSide.none,
      ),

      SpiritualNotebookTagTone.neutral => (
        notebookColors.neutralContainer,
        notebookColors.onNeutralContainer,
        BorderSide.none,
      ),

      SpiritualNotebookTagTone.outlinedNeutral => (
        notebookColors.neutralContainer,
        notebookColors.onNeutralContainer,
        BorderSide(color: notebookColors.neutral),
      ),
    };

    return DecoratedBox(
      key: SpiritualNotebookTagKeys.self,
      decoration: ShapeDecoration(
        color: background,
        shape: shape.copyWith(side: borderSide),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: sidePadding,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (icon case final icon?) Icon(icon, size: 12, color: foreground),
            Flexible(
              child: Text(
                labelIn(Translations.of(context)),
                key: SpiritualNotebookTagKeys.label,
                style: TextTheme.of(context).labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                maxLines: maxLines,
                overflow: maxLines == null ? null : TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum SpiritualNotebookTagTone { primary, neutral, outlinedNeutral }

abstract final class SpiritualNotebookTagKeys extends WidgetKeys {
  static const Key self = ValueKey((SpiritualNotebookTagKeys, #self));
  static const Key label = ValueKey((SpiritualNotebookTagKeys, #label));
}
