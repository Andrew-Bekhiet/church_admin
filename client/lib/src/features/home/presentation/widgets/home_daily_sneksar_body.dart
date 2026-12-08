import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// Today's sneksar: its date, then each commemoration numbered, in
/// Arabic-Indic digits.
class HomeDailySneksarBody extends StatelessWidget {
  final HomeDailySneksar sneksar;

  const HomeDailySneksarBody({required this.sneksar, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sneksar.date case final date?) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              top: 12,
            ),
            child: Text(
              date.withArabicDigits,
              key: HomeDailySneksarBodyKeys.date,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(),
        ],
        for (final (index, commemoration)
            in sneksar.commemorations.indexed) ...[
          if (index > 0) const Divider(indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  (index + 1).inArabicDigits,
                  key: HomeDailySneksarBodyKeys.numberFor(index),
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    commemoration.withArabicDigits,
                    style: textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

abstract final class HomeDailySneksarBodyKeys extends WidgetKeys {
  static const Key date = ValueKey((HomeDailySneksarBodyKeys, #date));

  static Key numberFor(int index) =>
      ValueKey((HomeDailySneksarBodyKeys, #numberFor, index));
}
