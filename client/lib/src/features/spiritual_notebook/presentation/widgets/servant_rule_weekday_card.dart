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
  Widget build(BuildContext context) => ServantRuleItemsCard(
    title: NotebookItemCatalog.weekdayLabel(weekday.weekday),
    rows: [
      for (final item in weekday.items)
        ServantRuleItemRow(
          item: item,
          source: item.cohortSourceInWords(known: knownCohorts),
          raised: item.raisedInWords(known: knownCohorts),
        ),
    ],
  );
}
