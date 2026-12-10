import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A rule's seven weekdays, for a servant who may not change it. An item a
/// class's or service's rule put there says where it comes from.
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
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final weekday in rule.weekdays) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8, bottom: 4),
            child: Text(
              NotebookItemCatalog.weekdayLabel(weekday.weekday),
              style: textTheme.titleSmall,
            ),
          ),
          Card.outlined(
            key: ServantRuleReadOnlyViewKeys.weekdayFor(weekday.weekday),
            color: ColorScheme.of(context).surfaceContainerLowest,
            child: Column(
              children: [
                for (final (index, item) in weekday.items.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: ServantRuleItemRow(
                      item: item,
                      source: item.cohortSourceInWords(known: knownCohorts),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

abstract final class ServantRuleReadOnlyViewKeys extends WidgetKeys {
  static Key weekdayFor(int weekday) =>
      ValueKey((ServantRuleReadOnlyViewKeys, #weekdayFor, weekday));
}
