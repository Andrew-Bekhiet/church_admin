import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// One weekday of a rule and its items, each with its target and, when a
/// class's or service's rule put it there, where it comes from.
class ServantRuleWeekdayCard extends StatelessWidget {
  final RuleWeekday weekday;

  /// The cohorts the app holds: they say whether the cohort an item comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  const ServantRuleWeekdayCard({
    required this.weekday,
    this.knownCohorts = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) => Card.outlined(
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
            style: TextTheme.of(context).titleSmall,
          ),
          for (final item in weekday.items)
            ServantRuleItemRow(
              item: item,
              source: item.cohortSourceInWords(known: knownCohorts),
              raised: item.raisedInWords(known: knownCohorts),
            ),
        ],
      ),
    ),
  );
}
