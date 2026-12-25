import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleTag extends StatelessWidget {
  static const double _radius = 10;

  final String label;
  final bool isLocked;
  final RuleTagTone tone;

  /// Null wraps as far as the label needs.
  final int? maxLines;

  const RuleTag({
    required this.label,
    this.isLocked = false,
    this.tone = RuleTagTone.neutral,
    this.maxLines,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SpiritualNotebookColors.of(context);
    final (background, foreground) = switch (tone) {
      RuleTagTone.neutral => (
        colors.neutralContainer,
        colors.onNeutralContainer,
      ),

      RuleTagTone.accent => (
        colors.warningContainer,
        colors.onWarningContainer,
      ),
    };

    return DecoratedBox(
      key: RuleTagKeys.box,
      decoration: ShapeDecoration(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 4,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (isLocked) Icon(Symbols.lock, size: 12, color: foreground),
            Flexible(
              child: Text(
                label,
                key: RuleTagKeys.label,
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

enum RuleTagTone { neutral, accent }

abstract final class RuleTagKeys extends WidgetKeys {
  static const Key box = ValueKey((RuleTagKeys, #box));
  static const Key label = ValueKey((RuleTagKeys, #label));
}
