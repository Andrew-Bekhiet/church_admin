import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/tappable_form_field.dart';
import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SpiritDataDateField extends StatelessWidget {
  static const int _earliestSelectableYear = 1900;

  final String label;
  final DateTime? initialValue;
  final void Function(DateTime?) onSaved;

  const SpiritDataDateField({
    required this.label,
    required this.initialValue,
    required this.onSaved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TappableFormField<DateTime?>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: (_, state) => InputDecoration(
        errorText: state.errorText,
        labelText: label,
        suffixIcon: state.isValid
            ? const Icon(Symbols.done, color: Colors.green)
            : const Icon(Symbols.close, color: Colors.red),
      ),
      initialValue: initialValue,
      onTap: (state) async {
        final picked = await _maybePickDate(
          context,
          state.value ?? clock.now(),
        );
        if (picked != null) {
          state.didChange(picked);
        }
      },
      builder: (_, state) => switch (state.value) {
        final value? => Text(DateFormat('yyyy/M/d').format(value)),
        null => null,
      },
      onSaved: onSaved,
      validator: (value) => value == null
          ? 'برجاء اختيار $label'
          : value.isBefore(clock.now().subtract(Person.maxSpiritDataAge))
          ? 'يجب أن يكون التاريخ منذ شهرين على الأكثر'
          : null,
    );
  }

  Future<DateTime?> _maybePickDate(
    BuildContext context,
    DateTime initialDate,
  ) async {
    final picked = await showDatePicker(
      helpText: label,
      locale: const Locale('ar', 'EG'),
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(_earliestSelectableYear),
      lastDate: clock.now(),
    );

    return picked == initialDate ? null : picked;
  }
}
