import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Whose rule it is, where it comes from and who set it; and the next rule
/// when one is coming.
///
/// The theme paints a card in `primaryContainer`, the same tan as `primary`,
/// so the card's lines take its on-colour.
class ServantOwnRuleHeader extends StatelessWidget {
  final String displayName;
  final String sourceLabel;

  /// Who set it, and from which day.
  final String setByLine;

  /// The day the next rule starts on; null when none is coming.
  final String? upcomingDate;

  const ServantOwnRuleHeader({
    required this.displayName,
    required this.sourceLabel,
    required this.setByLine,
    this.upcomingDate,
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
                  key: ServantOwnRuleHeaderKeys.name,
                  style: textTheme.titleMedium?.copyWith(color: onCard),
                ),
                Text(
                  sourceLabel,
                  key: ServantOwnRuleHeaderKeys.source,
                  style: textTheme.bodyMedium?.copyWith(
                    color: onCard,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  setByLine,
                  key: ServantOwnRuleHeaderKeys.setBy,
                  style: textTheme.bodySmall?.copyWith(color: onCard),
                ),
              ],
            ),
          ),
        ),
        if (upcomingDate case final date?)
          Card.filled(
            key: ServantOwnRuleHeaderKeys.upcomingBanner,
            color: colorScheme.primaryContainer,
            child: ListTile(
              leading: Icon(
                Symbols.event,
                color: colorScheme.onPrimaryContainer,
              ),
              title: Text(
                'قانون جديد يبدأ من ${date.leftToRightDate}',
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

abstract final class ServantOwnRuleHeaderKeys extends WidgetKeys {
  static const Key name = ValueKey((ServantOwnRuleHeaderKeys, #name));
  static const Key source = ValueKey((ServantOwnRuleHeaderKeys, #source));
  static const Key setBy = ValueKey((ServantOwnRuleHeaderKeys, #setBy));
  static const Key upcomingBanner = ValueKey(
    (ServantOwnRuleHeaderKeys, #upcomingBanner),
  );
}
