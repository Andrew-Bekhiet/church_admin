import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// One weekday of a rule and its items, each with its target.
class ServantRuleWeekdayCard extends StatelessWidget {
  final RuleWeekday weekday;

  const ServantRuleWeekdayCard({required this.weekday, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 14,
          top: 12,
          end: 14,
          bottom: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              NotebookItemCatalog.weekdayLabel(weekday.weekday),
              style: textTheme.titleSmall,
            ),
            for (final item in weekday.items)
              Row(
                spacing: 10,
                children: [
                  Icon(
                    NotebookItemCatalog.iconFor(item.key),
                    size: 20,
                    color: mutedColor,
                  ),
                  Expanded(
                    child: Text(
                      NotebookItemCatalog.labelFor(item.key),
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    item.isCheck
                        ? 'علامة'
                        : 'الهدف: ${item.target.inArabicDigits}',
                    style: textTheme.labelMedium?.copyWith(color: mutedColor),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
