import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantWeekStrip extends StatelessWidget {
  final List<DayRangeItem> days;
  final ValueChanged<String> onDaySelected;
  final String? selectedDay;
  final String? daySemanticHint;

  const ServantWeekStrip({
    required this.days,
    required this.onDaySelected,
    this.selectedDay,
    this.daySemanticHint,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 4,
        children: [
          for (final dayItem in days)
            Semantics(
              container: true,
              button: true,
              selected: dayItem.day == selectedDay,
              label: _dayLabel(dayItem),
              hint: daySemanticHint,
              child: InkWell(
                key: ServantWeekStripKeys.dayFor(dayItem.day),
                borderRadius: BorderRadius.circular(14),
                onTap: () => onDaySelected(dayItem.day),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: dayItem.day == selectedDay
                          ? colorScheme.primaryContainer
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4,
                        children: [
                          ExcludeSemantics(
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: dayItem.complete
                                  ? notebookColors.success
                                  : dayItem.marked
                                  ? notebookColors.warning
                                  : colorScheme.surfaceContainerHigh,
                              foregroundColor: dayItem.complete
                                  ? notebookColors.onSuccess
                                  : dayItem.marked
                                  ? notebookColors.onWarning
                                  : colorScheme.onSurfaceVariant,
                              child: Icon(
                                dayItem.complete
                                    ? Symbols.check
                                    : Symbols.remove,
                                size: 15,
                              ),
                            ),
                          ),
                          Text(
                            dayItem.day.length >= 10
                                ? dayItem.day.substring(8)
                                : dayItem.day,
                            style: textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _dayLabel(DayRangeItem dayItem) {
    final status = dayItem.complete
        ? 'مكتمل'
        : dayItem.marked
        ? 'معلّم جزئياً'
        : 'غير معلّم';

    return 'يوم ${dayItem.day}: $status';
  }
}

abstract final class ServantWeekStripKeys extends WidgetKeys {
  static Key dayFor(String day) =>
      ValueKey((ServantWeekStripKeys, #dayFor, day));
}
