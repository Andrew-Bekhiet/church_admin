import 'package:church_admin/church_admin.dart';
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 4,
        children: [
          for (final dayItem in days)
            ServantWeekStripDay(
              key: ServantWeekStripKeys.dayFor(dayItem.day),
              day: dayItem,
              isSelected: dayItem.day == selectedDay,
              semanticHint: daySemanticHint,
              onTap: () => onDaySelected(dayItem.day),
            ),
        ],
      ),
    );
  }
}

abstract final class ServantWeekStripKeys extends WidgetKeys {
  static Key dayFor(String day) =>
      ValueKey((ServantWeekStripKeys, #dayFor, day));
}
