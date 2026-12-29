import 'dart:async';

import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/known_field_name.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/birthday_filter.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/select_polygon.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/selected_names_text.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_enum_with_id.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/date_time_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/date_time_range_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/gender_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/multi_object_selection_field.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ValueInputWidget extends ConsumerWidget {
  final QueryableType? queryableType;
  final SearchableTypes searchableTypes;
  final FieldMetadata field;
  final Operator<Object?> operator;
  final Object? value;
  final void Function(Object?) onChanged;

  const ValueInputWidget({
    required this.field,
    required this.operator,
    required this.value,
    required this.onChanged,
    required this.queryableType,
    required this.searchableTypes,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).advancedSearch;

    if (!operator.acceptsValue) {
      return const SizedBox.shrink();
    }
    final Widget widget;

    switch (field) {
      case _ when KnownFieldName.birthday.isNameOf(field):
        widget = BirthdayFilter(
          value: value as String?,
          onChanged: onChanged,
        );

      case FieldMetadata<Gender>():
        widget = GenderField(
          initialValue: value as Gender?,
          onChanged: onChanged,
          allowsAny: true,
        );

      case FieldMetadata<bool>():
      case _ when operator is Operator<bool>:
        widget = CheckboxListTile(
          title: Text(texts.value.label),
          value: value as bool?,
          tristate: true,
          onChanged: onChanged,
        );

      case FieldMetadata<String>():
      case FieldMetadata<int>():
      case FieldMetadata<double>():
        widget = TextFormField(
          key: ValueInputWidgetKeys.textField,
          initialValue: value?.toString(),
          onChanged: (v) {
            if (field.type == int) {
              onChanged(int.tryParse(v));
            } else if (field.type == double) {
              onChanged(double.tryParse(v));
            } else {
              onChanged(v);
            }
          },
          keyboardType: field.type == int || field.type == double
              ? TextInputType.numberWithOptions(
                  signed: true,
                  decimal: field.type == double,
                )
              : TextInputType.text,
          decoration: InputDecoration(labelText: texts.value.label),
        );

      case FieldMetadata<Color>():
        widget = ColorField(
          initialValue: value as Color?,
          onChanged: onChanged,
        );

      case FieldMetadata<DateTime>() when operator is DateRangeOperator:
        widget = DateTimeRangeField(
          label: texts.value.period,
          initialValue: value as DateTimeRange?,
          onChanged: onChanged,
        );

      case FieldMetadata<DateTime>():
        widget = DateTimeField(
          label: texts.value.label,
          initialValue: value as DateTime?,
          onChanged: onChanged,
        );

      case FieldMetadata<Spatial>():
        widget = SelectPolygon(
          initialValue: value as Polygon?,
          onValueChanged: onChanged,
        );

      case FieldMetadata<LabeledEnum>(
            fieldQueryableType: QueryableType(:final enumValues, isEnum: true),
          )
          when operator is MultiSelectOperator:
        widget = MultiObjectSelectionField<ViewableEnumWithID>(
          listController: (s) => ViewableObjectListController(
            objectsPaginatableStream:
                ViewableEnumWithID.createPaginatableStream(
                  enumValues,
                  s,
                ),
          ),
          builder: (_, state) => switch (state.value) {
            final selected? => SelectedNamesText(selected: selected),
            null => null,
          },
          initialValue: (value as List<ViewableEnumWithID>? ?? []).toSet(),
          labelText: texts.value.chooseValues,
          nullable: false,
          onChanged: (v) => onChanged(v?.toList()),
        );

      case FieldMetadata<ViewableWithID>(
            fieldQueryableType: final type?,
          )
          when operator is MultiSelectOperator &&
              searchableTypes.canSearch(type):
        final dao = ref.read(databaseServiceProvider).daosByType[type.type];
        if (dao is! StreamableDAO) return const SizedBox.shrink();

        widget = MultiObjectSelectionField<ViewableWithID>(
          listController: (s) => ViewableObjectListController(
            objectsPaginatableStream: dao.streamAll(searchQuery: s),
          ),
          builder: (_, state) => switch (state.value) {
            final selected? => SelectedNamesText(selected: selected),
            null => null,
          },
          initialValue: (value as List<ViewableWithID>? ?? []).toSet(),
          labelText: texts.value.chooseValues,
          nullable: false,
          onChanged: (v) => onChanged(v?.toList()),
        );

      default:
        if (kDebugMode) {
          unawaited(
            LoggingService.I.warning(
              LogRecord(
                moduleName: 'FilterBuilder',
                data: {
                  'field': field.toJson(),
                  'operator': operator.serializationId,
                  'value': value.toString(),
                },
                message:
                    'No widget for type ${field.fieldQueryableType} and operator $operator',
              ),
            ),
          );
        }

        return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Container(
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
      child: widget,
    );
  }
}

abstract final class ValueInputWidgetKeys extends WidgetKeys {
  static const Key textField = ValueKey((ValueInputWidgetKeys, #textField));
}
