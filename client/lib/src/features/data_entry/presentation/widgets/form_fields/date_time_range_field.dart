import 'package:church_admin/church_admin.dart';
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
      decoration: (context, state) => ClearableDateFieldDecoration.build(
        label: label,
        nullable: nullable,
        decoration: decoration,
        state: state,
        onChanged: onChanged,
      ),
      builder: (context, state) {
        return state.value != null
            ? Row(
                children: [
                  const Text('من'),
                  Expanded(
                    child: Text(
                      dateFormat.format(state.value!.start),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('إلى'),
                  Expanded(
                    child: Text(
                      dateFormat.format(state.value!.end),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              )
            : null;
      },
      validator:
          validator ??
          (v) => v == null && !nullable ? 'برجاء ادخال $label' : null,
    );
  }
}

abstract final class DateTimeRangeFieldKeys extends WidgetKeys {
  static const Key self = ValueKey((DateTimeRangeFieldKeys, #self));
}
