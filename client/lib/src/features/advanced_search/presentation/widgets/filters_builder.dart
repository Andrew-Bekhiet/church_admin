import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_spelling.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/filter_builder.dart';
import 'package:collection/collection.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FiltersBuilder extends StatelessWidget {
  final QueryableType queryableType;
  final QueryableFields fields;
  final SearchableTypes searchableTypes;
  final List<Filter> filters;
  final void Function(List<Filter>) onChanged;
  final bool canAddManyFilters;

  const FiltersBuilder({
    required this.queryableType,
    required this.fields,
    required this.searchableTypes,
    required this.filters,
    required this.onChanged,
    this.canAddManyFilters = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final filterableFields = fields.filterableOf(queryableType);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...filters.mapIndexed(
          (i, filter) => FilterBuilder(
            queryableType: queryableType,
            fields: fields,
            searchableTypes: searchableTypes,
            filter: filter,
            onFieldChanged: (field) {
              final Filter newFilter;
              final fieldType = field.fieldQueryableType;
              if (fieldType != null && searchableTypes.needsSubField(field)) {
                final newField = field.redirectTo(
                  fields
                      .filterableOf(fieldType)
                      .firstWhere(searchableTypes.canStandAlone),
                );
                newFilter = Filter(
                  newField,
                  newField.operators.first,
                  null,
                );
              } else if (field.operators.firstOrNull
                  case final firstOperator?) {
                newFilter = Filter(field, firstOperator, null);
              } else {
                return;
              }

              onChanged(
                filters.mapIndexed((j, e) => i == j ? newFilter : e).toList(),
              );
            },
            onOperatorChanged: (operator) {
              onChanged(
                filters
                    .mapIndexed(
                      (j, e) => i == j
                          ? filter.copyWith(operator: operator, value: null)
                          : e,
                    )
                    .toList()
                    .cast(),
              );
            },
            onValueChanged: (value) {
              onChanged(
                filters
                    .mapIndexed(
                      (j, e) => i == j ? filter.copyWith(value: value) : e,
                    )
                    .toList()
                    .cast(),
              );
            },
            onFilterRemoved: () {
              onChanged(filters.whereIndexed((j, _) => i != j).toList());
            },
          ),
        ),
        if (filterableFields.isNotEmpty &&
            (canAddManyFilters || filters.isEmpty))
          ElevatedButton.icon(
            onPressed: () => onChanged([
              ...filters,
              Filter(
                filterableFields.first,
                filterableFields.first.operators.firstOrNull ??
                    filterableFields.first.operators.first,
                null,
              ),
            ]),
            icon: const Icon(Symbols.filter_alt),
            label: Text(
              Translations.of(context).advancedSearch.filters.add(
                typeLabel: queryableType.label.behindLam,
              ),
            ),
          ),
      ],
    );
  }
}
