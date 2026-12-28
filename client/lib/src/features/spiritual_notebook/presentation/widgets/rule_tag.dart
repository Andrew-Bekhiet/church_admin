import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A tag narrow enough for a rule's tile.
class RuleTag extends StatelessWidget {
  static const double _radius = 10;

  final String label;

  /// Null wraps as far as the label needs.
  final int? maxLines;

  const RuleTag({required this.label, this.maxLines, super.key});

  @override
  Widget build(BuildContext context) => SpiritualNotebookTag(
    label: label,
    tone: SpiritualNotebookTagTone.neutral,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    ),
    sidePadding: 4,
    maxLines: maxLines,
  );
}
