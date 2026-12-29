import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:material_ui/material_ui.dart';

/// «الكل» and one chip per category that has medals; null selects all.
class ServantMedalCategoryChips extends StatelessWidget {
  final List<MedalCategory> categories;
  final ValueChanged<MedalCategory?> onSelected;
  final MedalCategory? selected;

  const ServantMedalCategoryChips({
    required this.categories,
    required this.onSelected,
    this.selected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          FilterChip(
            key: ServantMedalCategoryChipsKeys.all,
            selected: selected == null,
            label: Text(texts.notebook.all),
            onSelected: (_) => onSelected(null),
          ),
          for (final category in categories)
            FilterChip(
              key: ServantMedalCategoryChipsKeys.categoryFor(category),
              selected: selected == category,
              label: Text(texts.notebookMedals.category(category: category)),
              onSelected: (_) => onSelected(category),
            ),
        ],
      ),
    );
  }
}

abstract final class ServantMedalCategoryChipsKeys extends WidgetKeys {
  static const Key all = ValueKey((ServantMedalCategoryChipsKeys, #all));

  static Key categoryFor(MedalCategory category) =>
      ValueKey((ServantMedalCategoryChipsKeys, #categoryFor, category));
}
