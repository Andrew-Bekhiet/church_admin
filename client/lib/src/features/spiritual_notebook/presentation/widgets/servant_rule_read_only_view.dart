import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A rule's seven weekdays, read only: on «قانوني», and on a member's rule
/// for a servant who may not change it. An item a class's or service's rule
/// put there says where it comes from.
class ServantRuleReadOnlyView extends StatelessWidget {
  final RuleView rule;

  /// The cohorts the app holds: they say whether the cohort an item comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  const ServantRuleReadOnlyView({
    required this.rule,
    this.knownCohorts = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      for (final weekday in rule.weekdays)
        ServantRuleWeekdayCard(
          key: ServantRuleReadOnlyViewKeys.weekdayFor(weekday.weekday),
          weekday: weekday,
          knownCohorts: knownCohorts,
        ),
    ],
  );
}

abstract final class ServantRuleReadOnlyViewKeys extends WidgetKeys {
  static Key weekdayFor(int weekday) =>
      ValueKey((ServantRuleReadOnlyViewKeys, #weekdayFor, weekday));
}
