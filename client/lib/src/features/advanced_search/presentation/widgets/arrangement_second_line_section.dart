import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/arrangement_section.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/field_path_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ArrangementSecondLineSection extends StatelessWidget {
  final QueryableType queryableType;
  final QueryableFields fields;
  final SearchableTypes searchableTypes;
  final IconData entityIcon;
  final ListArrangement arrangement;
  final ValueChanged<ListArrangement> onChanged;

  const ArrangementSecondLineSection({
    required this.queryableType,
    required this.fields,
    required this.searchableTypes,
    required this.entityIcon,
    required this.arrangement,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final chosenField = arrangement.secondLineField;

    return ArrangementSection(
      icon: Symbols.subtitles,
      title: texts.arrangementSecondLine.title,
      caption: texts.arrangementSecondLine.caption,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Symbols.sort),
              label: Text(
                texts.arrangementSecondLine.followSort,
                key: ArrangementSecondLineSectionKeys.followSort,
              ),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Symbols.tune),
              label: Text(
                texts.arrangementSecondLine.chooseAnother,
                key: ArrangementSecondLineSectionKeys.chooseSecondLine,
              ),
            ),
          ],
          selected: {chosenField != null},
          onSelectionChanged: (selection) {
            if (!selection.single) {
              onChanged(arrangement.withSecondLineField(null));

              return;
            }

            final field =
                arrangement.effectiveSecondLineField ??
                fields.orderableOf(queryableType).firstOrNull;
            if (field == null) return;

            onChanged(arrangement.withSecondLineField(field));
          },
        ),
        if (chosenField != null)
          FieldPathPicker(
            queryableType: queryableType,
            fields: fields,
            searchableTypes: searchableTypes,
            field: chosenField,
            onChanged: (newField) =>
                onChanged(arrangement.withSecondLineField(newField)),
          ),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: colorScheme.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
              children: [
                CircleAvatar(
                  backgroundColor: colorScheme.secondaryContainer,
                  foregroundColor: colorScheme.onSecondaryContainer,
                  child: Icon(entityIcon),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.45,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: colorScheme.outlineVariant,
                            shape: const StadiumBorder(),
                          ),
                          child: const SizedBox(height: 10),
                        ),
                      ),
                      Text(
                        switch (arrangement.effectiveSecondLineField) {
                          final shown? => FieldPathPicker.topLevelFieldOf(
                            queryableType,
                            shown,
                            fields: fields,
                          ).label,
                          null => texts.arrangementSecondLine.none,
                        },
                        key: ArrangementSecondLineSectionKeys.preview,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

abstract final class ArrangementSecondLineSectionKeys extends WidgetKeys {
  static const followSort = ValueKey((
    ArrangementSecondLineSectionKeys,
    #followSort,
  ));
  static const chooseSecondLine = ValueKey((
    ArrangementSecondLineSectionKeys,
    #chooseSecondLine,
  ));
  static const preview = ValueKey((ArrangementSecondLineSectionKeys, #preview));
}
