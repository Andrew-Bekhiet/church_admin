import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:material_ui/material_ui.dart';

/// The days of a week, oldest first, each a share of the row: at phone width
/// a day gets about 44 dp, under Material's 48, and all seven show whole
/// rather than the row scrolling the oldest day away.
class ServantWeekStrip extends StatelessWidget {
  final List<DayRangeItem> days;
  final ValueChanged<String> onDaySelected;
  final String? selectedDay;
  final String? daySemanticHint;

  /// The day being read from the Core.
  final String? busyDay;

  const ServantWeekStrip({
    required this.days,
    required this.onDaySelected,
    this.selectedDay,
    this.daySemanticHint,
    this.busyDay,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final dayItem in days)
          Expanded(
            child: ServantWeekStripDay(
              key: ServantWeekStripKeys.dayFor(dayItem.day),
              day: dayItem,
              isSelected: dayItem.day == selectedDay,
              isBusy: dayItem.day == busyDay,
              semanticHint: daySemanticHint,
              onTap: () => onDaySelected(dayItem.day),
            ),
          ),
      ],
    );
  }
}

abstract final class ServantWeekStripKeys extends WidgetKeys {
  static Key dayFor(String day) =>
      ValueKey((ServantWeekStripKeys, #dayFor, day));
}
