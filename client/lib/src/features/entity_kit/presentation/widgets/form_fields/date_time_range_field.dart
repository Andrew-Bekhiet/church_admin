import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/date_range_picker.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_form_field.dart';
import 'package:church_admin/src/features/entity_kit/utils/clearable_date_field_decoration.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class DateTimeRangeField extends StatelessWidget {
  final String label;
  final DateTimeRange? initialValue;
  final bool nullable;
  final DateFormat dateFormat;
  final DateTime? startFirstDate;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;
  final InputDecoration? decoration;

  final void Function(DateTimeRange?)? onChanged;
  final void Function(DateTimeRange?)? onSaved;
  final String? Function(DateTimeRange?)? validator;

  DateTimeRangeField({
    required this.label,
    this.nullable = false,
    this.startFirstDate,
    this.initialValue,
    DateFormat? dateFormat,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.autovalidateMode,
    this.focusNode,
    this.decoration,
    super.key,
  }) : dateFormat = dateFormat ?? DateFormat('yyyy/M/d');

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;

    return TappableFormField<DateTimeRange?>(
      key: DateTimeRangeFieldKeys.self,
      labelText: label,
      initialValue: initialValue,
      focusNode: focusNode,
      autovalidateMode: autovalidateMode,
      onSaved: onSaved,
      onTap: (state) async {
        final focusScope = FocusScope.of(context);

        final newValue = await DateRangePicker.show(
          context,
          initialRange: state.value,
          firstDate: startFirstDate ?? DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (newValue == null || newValue == state.value) return;

        state.didChange(newValue);
        onChanged?.call(newValue);
        if (nullable) focusScope.nextFocus();
      },
      decoration: (_, state) => ClearableDateFieldDecoration.build(
        label: label,
        nullable: nullable,
        decoration: decoration,
        state: state,
        onChanged: onChanged,
      ),
      builder: (_, state) {
        if (state.value case final range?) {
          return Row(
            children: [
              Text(texts.dateFields.rangeFrom),
              Expanded(
                child: Text(
                  dateFormat.format(range.start),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 8),
              Text(texts.dateFields.rangeTo),
              Expanded(
                child: Text(
                  dateFormat.format(range.end),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        }

        return null;
      },
      validator:
          validator ??
          (v) => v == null && !nullable
              ? texts.requiredField.enterMissing(label: label)
              : null,
    );
  }
}

abstract final class DateTimeRangeFieldKeys extends WidgetKeys {
  static const Key self = ValueKey((DateTimeRangeFieldKeys, #self));
}
