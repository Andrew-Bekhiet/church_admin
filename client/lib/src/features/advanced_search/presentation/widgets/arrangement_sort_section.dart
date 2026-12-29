import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/arrangement_section.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/order_by_widget.dart';
import 'package:collection/collection.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ArrangementSortSection extends StatelessWidget {
  final QueryableType queryableType;
  final QueryableFields fields;
  final SearchableTypes searchableTypes;
  final ListArrangement arrangement;
  final ValueChanged<ListArrangement> onChanged;

  const ArrangementSortSection({
    required this.queryableType,
    required this.fields,
    required this.searchableTypes,
    required this.arrangement,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;
    final orderBy = arrangement.orderBy;

    return ArrangementSection(
      icon: Symbols.sort,
      title: texts.arrangementSort.title,
      caption: texts.arrangementSort.caption,
      children: [
        ...orderBy.mapIndexed(
          (i, row) => OrderByWidget(
            selectedQueryableType: queryableType,
            fields: fields,
            searchableTypes: searchableTypes,
            orderBy: row,
            labelText: i == 0
                ? texts.arrangementSort.firstSort
                : texts.arrangementSort.nextSort,
            onChanged: (newValue) => onChanged(
              arrangement.withOrderBy(
                orderBy.mapIndexed((j, o) => j == i ? newValue : o).toList(),
              ),
            ),
            onRemoved: i == 0
                ? null
                : () => onChanged(
                    arrangement.withOrderBy(
                      orderBy.whereIndexed((j, _) => j != i).toList(),
                    ),
                  ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: ArrangementSortSectionKeys.addSort,
            onPressed: fields.orderableOf(queryableType).isEmpty
                ? null
                : () => onChanged(
                    arrangement.withOrderBy([
                      ...orderBy,
                      OrderBy(
                        field: fields
                            .orderableOf(queryableType)
                            .firstWhere(
                              (f) => f != queryableType.keyField,
                              orElse: () =>
                                  fields.orderableOf(queryableType).first,
                            ),
                      ),
                    ]),
                  ),
            icon: const Icon(Symbols.add),
            label: Text(texts.arrangementSort.add),
          ),
        ),
      ],
    );
  }
}

abstract final class ArrangementSortSectionKeys extends WidgetKeys {
  static const addSort = ValueKey((ArrangementSortSectionKeys, #addSort));
}
