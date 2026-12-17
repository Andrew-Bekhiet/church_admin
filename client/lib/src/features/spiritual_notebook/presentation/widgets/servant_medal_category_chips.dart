import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// «الكل» and one chip per medal category; null selects all.
class ServantMedalCategoryChips extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const ServantMedalCategoryChips({
    required this.categories,
    required this.onSelected,
    this.selected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          FilterChip(
            selected: selected == null,
            label: const Text('الكل'),
            onSelected: (_) => onSelected(null),
          ),
          for (final category in categories)
            FilterChip(
              selected: selected == category,
              label: Text(NotebookItemCatalog.medalCategoryLabel(category)),
              onSelected: (_) => onSelected(category),
            ),
        ],
      ),
    );
  }
}
