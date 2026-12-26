import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedWeekdayField<E extends Object> extends StatelessWidget {
  final AdvancedFieldController<int?, E> field;
  final String label;
  final ErrorTranslator<E> translateError;
  final bool enabled;

  const AdvancedWeekdayField({
    required this.field,
    required this.label,
    required this.translateError,
    this.enabled = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return AdvancedFieldBuilder<int?, E>(
      field: field,
      builder: (context, state, _) {
        final error = state.error;

        return Focus(
          focusNode: field.focusNode,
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
                  for (final weekday
                      in AutoAttendanceSchedule.weekdaysFromSunday)
                    ChoiceChip(
                      key: AdvancedWeekdayFieldKeys.chipFor(weekday),
                      label: Text(
                        AutoAttendanceSchedule.nameOfWeekday(weekday),
                      ),
                      showCheckmark: false,
                      selected: state.value == weekday,
                      side: BorderSide(
                        color: error == null
                            ? colorScheme.outline
                            : colorScheme.error,
                      ),
                      onSelected: state.readOnly || !enabled
                          ? null
                          : (_) => field.setValue(weekday),
                    ),
                ],
              ),
              if (error != null)
                Text(
                  translateError(error),
                  key: AdvancedWeekdayFieldKeys.error,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

abstract final class AdvancedWeekdayFieldKeys extends WidgetKeys {
  static const Key error = ValueKey((AdvancedWeekdayFieldKeys, #error));

  static Key chipFor(int weekday) =>
      ValueKey((AdvancedWeekdayFieldKeys, #chipFor, weekday));
}
