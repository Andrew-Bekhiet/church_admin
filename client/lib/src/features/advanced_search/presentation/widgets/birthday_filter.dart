import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BirthdayFilter extends StatelessWidget {
  static final DateFormat _monthFormat = DateFormat('MM', 'en_US');
  static final DateFormat _dayFormat = DateFormat('dd', 'en_US');
  static const String _anyValue = '%';

  final String? value;
  final void Function(String? value) onChanged;
  const BirthdayFilter({
    required this.value,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;

    final [parsedMonth, parsedDay] = switch (value?.split('-')) {
      [final month, final day] => [int.tryParse(month), int.tryParse(day)],
      _ => [DateTime.now().month, DateTime.now().day],
    };

    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            initialValue: parsedMonth,
            onChanged: (v) => _onDateChanged(v, parsedDay),
            items: List.generate(12, (i) => i + 1)
                .map(
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Text(
                      DateFormat.MMMM('ar-EG').format(DateTime(0, i)),
                    ),
                  ),
                )
                .toList(),
            isExpanded: true,
          ),
        ),
        const SizedBox(width: 3),
        Expanded(
          child: DropdownButtonFormField<int?>(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            initialValue: parsedDay,
            onChanged: (v) => _onDateChanged(parsedMonth, v),
            items: [null, ...List.generate(31, (i) => i + 1)]
                .map(
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Text(i?.toString() ?? texts.birthday.anyDay),
                  ),
                )
                .toList(),
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  void _onDateChanged(int? newMonth, int? newDay) {
    final month = switch (newMonth) {
      final month? => _monthFormat.format(DateTime(0, month)),
      null => _anyValue,
    };
    final day = switch (newDay) {
      final day? => _dayFormat.format(DateTime(0, DateTime.january, day)),
      null => _anyValue,
    };

    onChanged('$month-$day');
  }
}
