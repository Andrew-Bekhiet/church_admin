import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A tag narrow enough for a rule's tile.
class RuleTag extends StatelessWidget {
  static const double _radius = 10;

  final String label;
  final bool isLocked;

  /// Null wraps as far as the label needs.
  final int? maxLines;

  const RuleTag({
    required this.label,
    this.isLocked = false,
    this.maxLines,
    super.key,
  });

  @override
  Widget build(BuildContext context) => SpiritualNotebookTag(
    labelIn: (_) => label,
    icon: isLocked ? Symbols.lock : null,
    tone: SpiritualNotebookTagTone.neutral,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    ),
    sidePadding: 4,
    maxLines: maxLines,
  );
}
