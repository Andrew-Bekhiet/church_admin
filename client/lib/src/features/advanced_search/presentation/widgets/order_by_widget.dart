import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/field_path_picker.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class OrderByWidget extends StatelessWidget {
  final QueryableType selectedQueryableType;
  final QueryableFields fields;
  final SearchableTypes searchableTypes;
  final OrderBy orderBy;
  final void Function(OrderBy) onChanged;
  final String? labelText;
  final void Function()? onRemoved;

  const OrderByWidget({
    required this.selectedQueryableType,
    required this.fields,
    required this.searchableTypes,
    required this.orderBy,
    required this.onChanged,
    this.labelText,
    this.onRemoved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;
    final themeData = Theme.of(context);

    return FieldPathPicker(
      queryableType: selectedQueryableType,
      fields: fields,
      searchableTypes: searchableTypes,
      field: orderBy.field,
      labelText: labelText ?? texts.screen.sortedBy,
      onChanged: (newField) => onChanged(
        OrderBy(field: newField, value: orderBy.value),
      ),
      leafTrailing: [
        Expanded(
          child: InkWell(
            key: OrderByWidgetKeys.directionToggle,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            onTap: () => onChanged(
              orderBy.copyWith(
                value: switch (orderBy.value) {
                  OrderByValue.asc => OrderByValue.desc,
                  OrderByValue.desc => OrderByValue.asc,
                },
              ),
            ),
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  AnimatedRotation(
                    duration: Durations.medium1,
                    turns: orderBy.value == OrderByValue.asc ? 0 : 0.5,
                    child: const Icon(Symbols.arrow_upward_rounded),
                  ),
                  Expanded(
                    child: Text(
                      switch (orderBy.value) {
                        OrderByValue.asc => texts.sortDirection.ascending,
                        OrderByValue.desc => texts.sortDirection.descending,
                      },
                      textAlign: TextAlign.center,
                      style: themeData.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onRemoved != null)
          IconButton(
            key: OrderByWidgetKeys.removeButton,
            onPressed: onRemoved,
            icon: const Icon(Symbols.clear),
          ),
      ],
    );
  }
}

abstract final class OrderByWidgetKeys extends WidgetKeys {
  static const directionToggle = ValueKey((
    OrderByWidgetKeys,
    #directionToggle,
  ));
  static const Key removeButton = ValueKey((OrderByWidgetKeys, #removeButton));
}
