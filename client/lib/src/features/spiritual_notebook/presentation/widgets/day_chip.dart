import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class DayChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const DayChip({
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
      color: isSelected ? WidgetStatePropertyAll(colors.warning) : null,
      labelStyle: TextTheme.of(context).titleMedium?.copyWith(
        color: isSelected
            ? colors.onWarning
            : ColorScheme.of(context).onSurface,
      ),
      checkmarkColor: colors.onWarning,
      onSelected: onSelected,
    );
  }
}
