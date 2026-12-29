import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:material_ui/material_ui.dart';

class ServantLastSevenDaysCard extends StatelessWidget {
  final List<DayRangeItem> days;
  final int completeDaysCount;

  /// The day whose marks are being read.
  final String? openingDay;
  final ValueChanged<String> onDaySelected;

  const ServantLastSevenDaysCard({
    required this.days,
    required this.completeDaysCount,
    required this.openingDay,
    required this.onDaySelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookClass;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Card.outlined(
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 4,
          vertical: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      texts.lastSevenDays.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    texts.lastSevenDays.complete(
                      count: completeDaysCount,
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ServantWeekStrip(
              days: days,
              daySemanticHint: texts.lastSevenDays.dayHint,
              onDaySelected: onDaySelected,
              busyDay: openingDay,
            ),
          ],
        ),
      ),
    );
  }
}
