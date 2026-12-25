import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleTag extends StatelessWidget {
  final String label;
  final bool isLocked;
  final RuleTagTone tone;

  const RuleTag({
    required this.label,
    this.isLocked = false,
    this.tone = RuleTagTone.neutral,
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

    return SpiritualNotebookPill(
      pillKey: RuleTagKeys.pill,
      color: background,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (isLocked) Icon(Symbols.lock, size: 12, color: foreground),
          Flexible(
            child: Text(
              label,
              key: RuleTagKeys.label,
              textAlign: TextAlign.center,
              style: TextTheme.of(context).labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum RuleTagTone { neutral, accent }

abstract final class RuleTagKeys extends WidgetKeys {
  static const Key pill = ValueKey((RuleTagKeys, #pill));
  static const Key label = ValueKey((RuleTagKeys, #label));
}
