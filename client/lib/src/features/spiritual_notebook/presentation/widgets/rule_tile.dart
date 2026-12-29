import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/painters/dashed_tile_border_painter.dart';
import 'package:material_ui/material_ui.dart';

/// Filled when the rule has its item, dashed when it does not.
class RuleTile extends StatelessWidget {
  static const double _radius = 16;

  final bool isInRule;

  /// Whether every tile beside it is in the rule too, so none has to say so.
  final bool isReadOnly;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const RuleTile({
    required this.isInRule,
    required this.isReadOnly,
    required this.child,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: 6,
      vertical: 10,
    ),
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;
    final colorScheme = ColorScheme.of(context);

    return Semantics(
      container: true,
      button: onTap != null,
      value: switch ((isReadOnly, isInRule)) {
        (true, _) => null,
        (false, true) => texts.item.inRule,
        (false, false) => texts.item.notInRule,
      },
      child: CustomPaint(
        key: RuleTileKeys.border,
        foregroundPainter: isInRule
            ? null
            : DashedTileBorderPainter(
                color: colorScheme.outline,
                radius: _radius,
              ),
        child: Material(
          color: isInRule
              ? colorScheme.surfaceContainerLowest
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius),
            side: isInRule
                ? BorderSide(color: colorScheme.outlineVariant)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class RuleTileKeys extends WidgetKeys {
  static const Key border = ValueKey((RuleTileKeys, #border));
}
