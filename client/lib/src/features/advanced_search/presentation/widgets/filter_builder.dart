import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/redirecting_field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/presentation/utils/operator_label.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/value_input_widget.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FilterBuilder extends StatelessWidget {
  final QueryableType queryableType;
  final QueryableFields fields;
  final SearchableTypes searchableTypes;
  final Filter filter;
  final void Function(FieldMetadata<Object> newField) onFieldChanged;
  final void Function(Operator<Object?> newOperator) onOperatorChanged;
  final void Function(Object? value) onValueChanged;
  final void Function() onFilterRemoved;

  const FilterBuilder({
    required this.queryableType,
    required this.fields,
    required this.searchableTypes,
    required this.filter,
    required this.onFieldChanged,
    required this.onOperatorChanged,
    required this.onValueChanged,
    required this.onFilterRemoved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filterableFields = fields.filterableOf(queryableType).toList();

    final Filter(:field, :operator, :value) = filter;
    final FieldMetadata parentField;
    final FieldMetadata? childField;

    if (field is RedirectingFieldMetadata &&
        field.isExpandable &&
        filterableFields.contains(field.parentField)) {
      parentField = field.parentField;
      childField = field.targetField;
    } else {
      parentField = field;
      childField = null;
    }
    final parentFieldType = parentField.fieldQueryableType;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<FieldMetadata<Object>>(
                  key: FilterBuilderKeys.fieldDropdown,
                  decoration: InputDecoration(
                    labelText: Translations.of(context)
                        .advancedSearch
                        .filter
                        .condition,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                  isExpanded: true,
                  initialValue: parentField,
                  items: filterableFields
                      .map(
                        (f) => DropdownMenuItem(
                          key: FilterBuilderKeys.fieldItem(f),
                          alignment: Alignment.center,
                          value: f,
                          child: Text(f.label, textAlign: TextAlign.center),
                        ),
                      )
                      .toList(),
                  onChanged: (f) {
                    if (f != null) onFieldChanged(f);
                  },
                ),
              ),
              const SizedBox(width: 3),
              if (parentField.operators.isNotEmpty && childField == null)
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<Operator<Object?>>(
                    key: FilterBuilderKeys.operatorDropdown,
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    isExpanded: true,
                    initialValue: operator,
                    items: parentField.operators
                        .map(
                          (o) => DropdownMenuItem(
                            key: FilterBuilderKeys.operatorItem(o),
                            alignment: Alignment.center,
                            value: o,
                            child: Text(
                              o.labelIn(Translations.of(context)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (o) {
                      if (o != null) onOperatorChanged(o);
                    },
                  ),
                ),
              IconButton(
                onPressed: onFilterRemoved,
                icon: const Icon(Symbols.clear),
              ),
            ],
          ),
          if (parentField.operators.isNotEmpty && childField == null)
            ValueInputWidget(
              key: ValueKey((queryableType, parentField)),
              queryableType: queryableType,
              searchableTypes: searchableTypes,
              field: parentField,
              operator: operator,
              value: value,
              onChanged: onValueChanged,
            )
          else if (childField != null && parentFieldType != null)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color:
                        theme.inputDecorationTheme.border?.borderSide.color ??
                        theme.colorScheme.primary,
                    width: 1.2,
                  ),
                ),
              ),
              child: FilterBuilder(
                queryableType: parentFieldType,
                fields: fields,
                searchableTypes: searchableTypes,
                filter: Filter(childField, operator, value),
                onFieldChanged: (newField) {
                  final fieldType = field.fieldQueryableType;
                  if (fieldType != null &&
                      searchableTypes.needsSubField(field)) {
                    onFieldChanged(
                      parentField.redirectTo(
                        field.redirectTo(
                          fields
                              .filterableOf(fieldType)
                              .firstWhere(searchableTypes.canStandAlone),
                        ),
                      ),
                    );
                  } else {
                    onFieldChanged(parentField.redirectTo(newField));
                  }
                },
                onOperatorChanged: onOperatorChanged,
                onValueChanged: onValueChanged,
                onFilterRemoved: onFilterRemoved,
              ),
            ),
        ],
      ),
    );
  }
}

abstract final class FilterBuilderKeys extends WidgetKeys {
  static const Key fieldDropdown = ValueKey((
    FilterBuilderKeys,
    #fieldDropdown,
  ));
  static const Key operatorDropdown = ValueKey((
    FilterBuilderKeys,
    #operatorDropdown,
  ));

  static Key fieldItem(FieldMetadata field) =>
      ValueKey((FilterBuilderKeys, #fieldItem, field.name));

  static Key operatorItem(Operator<Object?> operator) =>
      ValueKey((FilterBuilderKeys, #operatorItem, operator.serializationId));
}
