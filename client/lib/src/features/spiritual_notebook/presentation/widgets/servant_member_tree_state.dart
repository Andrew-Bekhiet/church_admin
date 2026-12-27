import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's tree in his row: its shape, tinted by how thirsty the
/// Core says it is, and for how long.
class ServantMemberTreeState extends StatelessWidget {
  static const double _iconSize = 16;

  final int stage;
  final TreeThirstState thirstState;
  final String? shapeLabel;
  final String? thirstyFor;

  const ServantMemberTreeState({
    required this.stage,
    required this.thirstState,
    this.shapeLabel,
    this.thirstyFor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final iconColor = notebookColors.thirstColor(thirstState);
    final backgroundColor = notebookColors.thirstContainerColor(thirstState);
    final textColor = notebookColors.onThirstContainerColor(thirstState);
    final texts = Translations.of(context);
    final displayLabel = _displayLabelIn(texts);
    final thirstyText = _thirstyText();
    final semanticLabel = thirstyText != null
        ? texts.notebookClass.memberTree.semantics(
            tree: displayLabel,
            thirst: thirstyText,
          )
        : displayLabel;

    return Semantics(
      key: ServantMemberTreeStateKeys.self,
      container: true,
      excludeSemantics: true,
      label: semanticLabel,
      child: DecoratedBox(
        key: ServantMemberTreeStateKeys.chip,
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(
                Symbols.park,
                key: ServantMemberTreeStateKeys.icon,
                size: _iconSize,
                color: iconColor,
              ),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: displayLabel,
                        style: textTheme.labelMedium?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (thirstyText case final text?)
                        TextSpan(
                          text: ' · $text',
                          style: textTheme.labelMedium?.copyWith(
                            color: textColor,
                          ),
                        ),
                    ],
                  ),
                  key: ServantMemberTreeStateKeys.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _displayLabelIn(Translations texts) {
    if (stage <= 0) return texts.notebookClass.memberTree.none;
    if (shapeLabel case final label? when label.isNotEmpty) return label;

    return NotebookItemCatalog.treeShapeLabel(texts, null);
  }

  String? _thirstyText() {
    if (stage <= 0) return null;
    final trimmed = thirstyFor?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    return t.notebookClass.memberTree.thirstyFor(duration: trimmed);
  }
}

abstract final class ServantMemberTreeStateKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantMemberTreeStateKeys, #self));
  static const Key chip = ValueKey((ServantMemberTreeStateKeys, #chip));
  static const Key icon = ValueKey((ServantMemberTreeStateKeys, #icon));
  static const Key label = ValueKey((ServantMemberTreeStateKeys, #label));
}
