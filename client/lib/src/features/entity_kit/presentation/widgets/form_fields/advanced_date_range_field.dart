import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/date_range_picker.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedDateRangeField<E extends Object> extends StatelessWidget {
  static final DateFormat _dateFormat = DateFormat('yyyy/M/d');

  final AdvancedFieldController<DateTimeRange?, E> field;
  final String label;
  final ErrorTranslator<E> translateError;
  final DateTime firstDate;
  final DateTime lastDate;

  const AdvancedDateRangeField({
    required this.field,
    required this.label,
    required this.translateError,
    required this.firstDate,
    required this.lastDate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;

    return AdvancedFieldBuilder<DateTimeRange?, E>(
      field: field,
      builder: (context, state, _) {
        final range = state.value;
        final error = state.error;

        return TappableInputField<DateTimeRange?>(
          key: AdvancedDateRangeFieldKeys.self,
          value: range,
          isEmpty: range == null,
          focusNode: field.focusNode,
          decoration: InputDecoration(
            labelText: label,
            errorText: error == null ? null : translateError(error),
            suffixIcon: range != null && !state.readOnly
                ? IconButton(
                    tooltip: texts.dateFields.clearTooltip,
                    onPressed: () => field.setValue(null),
                    icon: const Icon(Symbols.delete),
                  )
                : null,
          ),
          onTap: state.readOnly ? null : () => _pickRange(context),
          child: switch (range) {
            null => null,
            DateTimeRange(:final start, :final end) => Row(
              spacing: 8,
              children: [
                Text(texts.dateFields.rangeFrom),
                Expanded(
                  child: Text(
                    _dateFormat.format(start),
                    textAlign: TextAlign.center,
                  ),
                ),
                Text(texts.dateFields.rangeTo),
                Expanded(
                  child: Text(
                    _dateFormat.format(end),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          },
        );
      },
    );
  }

  Future<void> _pickRange(BuildContext context) async {
    final range = await DateRangePicker.show(
      context,
      initialRange: field.fieldValue,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (range == null || field.isDisposed) return;

    if (range != field.fieldValue) field.setValue(range);
  }
}

abstract final class AdvancedDateRangeFieldKeys extends WidgetKeys {
  static const Key self = ValueKey((AdvancedDateRangeFieldKeys, #self));
}
