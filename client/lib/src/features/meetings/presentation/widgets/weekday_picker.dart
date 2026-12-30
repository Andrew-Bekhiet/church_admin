import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:material_ui/material_ui.dart';

class WeekdayPicker extends StatelessWidget {
  final int? weekday;
  final String label;
  final String? errorText;
  final FocusNode focusNode;
  final ValueChanged<int>? onChanged;

  const WeekdayPicker({
    required this.weekday,
    required this.label,
    required this.errorText,
    required this.focusNode,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final errorText = this.errorText;
    final onChanged = this.onChanged;

    return Focus(
      focusNode: focusNode,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(label, style: textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final option in AutoAttendanceSchedule.weekdaysFromSunday)
                ChoiceChip(
                  key: WeekdayPickerKeys.chipFor(option),
                  label: Text(AutoAttendanceSchedule.nameOfWeekday(option)),
                  showCheckmark: false,
                  selected: weekday == option,
                  side: BorderSide(
                    color: errorText == null
                        ? colorScheme.outline
                        : colorScheme.error,
                  ),
                  onSelected: onChanged == null
                      ? null
                      : (_) => onChanged(option),
                ),
            ],
          ),
          if (errorText != null)
            Text(
              errorText,
              key: WeekdayPickerKeys.error,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
        ],
      ),
    );
  }
}

abstract final class WeekdayPickerKeys extends WidgetKeys {
  static const Key error = ValueKey((WeekdayPickerKeys, #error));

  static Key chipFor(int weekday) =>
      ValueKey((WeekdayPickerKeys, #chipFor, weekday));
}
