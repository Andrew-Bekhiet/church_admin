import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_ui/material_ui.dart';

class NotebookChoiceChip extends StatelessWidget {
  final String label;
  final bool isSelected;

  final ValueChanged<bool>? onSelected;

  const NotebookChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SpiritualNotebookColors.of(context);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      color: isSelected ? WidgetStatePropertyAll(colors.accent) : null,
      labelStyle: TextTheme.of(context).titleMedium?.copyWith(
        color: isSelected ? colors.onAccent : ColorScheme.of(context).onSurface,
      ),
      checkmarkColor: colors.onAccent,
      onSelected: onSelected,
    );
  }
}
