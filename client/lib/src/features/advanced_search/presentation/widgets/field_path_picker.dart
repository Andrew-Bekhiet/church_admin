import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/redirecting_field_metadata.dart';
import 'package:material_ui/material_ui.dart';

class FieldPathPicker extends StatelessWidget {
  static FieldMetadata topLevelFieldOf(
    QueryableType queryableType,
    FieldMetadata field, {
    required QueryableFields fields,
  }) => switch (field) {
    RedirectingFieldMetadata(isExpandable: true, :final parentField)
        when fields.orderableOf(queryableType).contains(parentField) =>
      parentField,
    _ => field,
  };

  final QueryableType queryableType;
  final QueryableFields fields;
  final SearchableTypes searchableTypes;
  final FieldMetadata field;
  final ValueChanged<FieldMetadata> onChanged;
  final List<Widget> leafTrailing;
  final String? labelText;

  const FieldPathPicker({
    required this.queryableType,
    required this.fields,
    required this.searchableTypes,
    required this.field,
    required this.onChanged,
    this.leafTrailing = const [],
    this.labelText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);

    final orderableFields = fields.orderableOf(queryableType).toList();
    final parentField = topLevelFieldOf(
      queryableType,
      field,
      fields: fields,
    );
    final parentFieldType = parentField.fieldQueryableType;
    final childField = switch (field) {
      RedirectingFieldMetadata(:final targetField)
          when parentField != field && parentFieldType != null =>
        targetField,
      _ => null,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: DropdownButtonFormField<FieldMetadata>(
                  key: ValueKey(parentField),
                  decoration: InputDecoration(labelText: labelText),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                  isExpanded: true,
                  initialValue: parentField,
                  items: orderableFields
                      .map(
                        (p) => DropdownMenuItem(
                          alignment: Alignment.center,
                          value: p,
                          child: Text(
                            p.label,
                            key: FieldPathPickerKeys.optionFor(p),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (selected) {
                    if (selected == null) {
                      return;
                    }

                    onChanged(_redirectedToSelectableSubField(selected));
                  },
                ),
              ),
              if (childField == null) ...leafTrailing,
            ],
          ),
          if (childField != null && parentFieldType != null)
            DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color:
                        themeData
                            .inputDecorationTheme
                            .border
                            ?.borderSide
                            .color ??
                        themeData.colorScheme.primary,
                    width: 1.2,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: FieldPathPicker(
                  queryableType: parentFieldType,
                  fields: fields,
                  searchableTypes: searchableTypes,
                  field: childField,
                  labelText: labelText,
                  onChanged: (newField) =>
                      onChanged(parentField.redirectTo(newField)),
                  leafTrailing: leafTrailing,
                ),
              ),
            ),
        ],
      ),
    );
  }

  FieldMetadata _redirectedToSelectableSubField(FieldMetadata selected) {
    final selectedType = selected.fieldQueryableType;
    if (selectedType == null || !searchableTypes.needsSubField(selected)) {
      return selected;
    }

    return selected.redirectTo(
      fields
          .orderableOf(selectedType)
          .firstWhere(searchableTypes.canStandAlone),
    );
  }
}

abstract final class FieldPathPickerKeys extends WidgetKeys {
  static Key optionFor(FieldMetadata field) =>
      ValueKey((FieldPathPickerKeys, #optionFor, field.name));
}
