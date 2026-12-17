import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Whose rule it is, where it comes from and who set it; and the next rule
/// when one is coming. «قانوني» and a member's rule share it.
///
/// The theme paints a card in `primaryContainer`, the same tan as `primary`,
/// so the card's lines take its on-colour.
class ServantRuleHeader extends StatelessWidget {
  /// Whose rule it is.
  final String displayName;
  final RuleView rule;

  /// The cohorts the app holds: they say whether the cohort a rule comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  /// Whether it is the servant's own rule, «قانوني», not a member's.
  final bool ownRule;

  const ServantRuleHeader({
    required this.displayName,
    required this.rule,
    required this.ownRule,
    this.knownCohorts = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final onCard = colorScheme.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Card.outlined(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  displayName,
                  key: ServantRuleHeaderKeys.name,
                  style: textTheme.titleMedium?.copyWith(color: onCard),
                ),
                Text(
                  rule.fullRuleSource?.origin(known: knownCohorts) ??
                      rule.source.label,
                  key: ServantRuleHeaderKeys.source,
                  style: textTheme.bodyMedium?.copyWith(
                    color: onCard,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  rule.setByInWords(ownRule: ownRule),
                  key: ServantRuleHeaderKeys.setBy,
                  style: textTheme.bodySmall?.copyWith(color: onCard),
                ),
              ],
            ),
          ),
        ),
        if (rule.upcoming case final upcoming?)
          Card.filled(
            key: ServantRuleHeaderKeys.upcomingBanner,
            color: colorScheme.primaryContainer,
            child: ListTile(
              leading: Icon(
                Symbols.event,
                color: colorScheme.onPrimaryContainer,
              ),
              title: Text(
                'قانون جديد يبدأ من '
                '${upcoming.effectiveDate?.leftToRightDate ?? ''}',
                key: ServantRuleHeaderKeys.upcomingStart,
                style: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

abstract final class ServantRuleHeaderKeys extends WidgetKeys {
  static const Key name = ValueKey((ServantRuleHeaderKeys, #name));
  static const Key source = ValueKey((ServantRuleHeaderKeys, #source));
  static const Key setBy = ValueKey((ServantRuleHeaderKeys, #setBy));
  static const Key upcomingBanner = ValueKey(
    (ServantRuleHeaderKeys, #upcomingBanner),
  );
  static const Key upcomingStart = ValueKey(
    (ServantRuleHeaderKeys, #upcomingStart),
  );
}
