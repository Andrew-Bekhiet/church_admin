import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Whose rule it is, where it comes from and who set it; and the next rule
/// when one is coming.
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
                Text(displayName, style: textTheme.titleMedium),
                Text(
                  sourceLabel,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
                Text(
                  setByLine,
                  key: ServantOwnRuleScreenKeys.setBy,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (upcomingDate case final date?)
          Card.filled(
            key: ServantOwnRuleScreenKeys.upcomingBanner,
            color: colorScheme.primaryContainer,
            child: ListTile(
              leading: Icon(
                Symbols.event,
                color: colorScheme.onPrimaryContainer,
              ),
              title: Text(
                'قانون جديد يبدأ من $date',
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
