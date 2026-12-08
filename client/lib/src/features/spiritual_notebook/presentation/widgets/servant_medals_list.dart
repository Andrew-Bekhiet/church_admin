import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The earned medals, then the ones still to come.
class ServantMedalsList extends StatelessWidget {
  final List<EarnedMedal> earned;
  final List<LockedMedal> locked;

  const ServantMedalsList({
    required this.earned,
    required this.locked,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final sectionTitleStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          'الأوسمة المكتسبة (${earned.length.inArabicDigits})',
          style: sectionTitleStyle,
        ),
        if (earned.isEmpty)
          Text(
            'مفيش أوسمة مكتسبة في الفئة دي لسه.',
            style: textTheme.bodyMedium?.copyWith(
              color: ColorScheme.of(context).onSurfaceVariant,
            ),
          )
        else
          Card.outlined(
            child: Column(
              children: [
                for (final (i, medal) in earned.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ServantEarnedMedalTile(
                    key: ServantMedalsListKeys.earnedFor(medal.key),
                    medal: medal,
                  ),
                ],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 8),
          child: Text(
            'الأوسمة القادمة (${locked.length.inArabicDigits})',
            style: sectionTitleStyle,
          ),
        ),
        if (locked.isNotEmpty)
          Card.outlined(
            child: Column(
              children: [
                for (final (i, medal) in locked.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ServantLockedMedalTile(
                    key: ServantMedalsListKeys.lockedFor(medal.key),
                    medal: medal,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

abstract final class ServantMedalsListKeys extends WidgetKeys {
  static Key earnedFor(String medalKey) =>
      ValueKey((ServantMedalsListKeys, #earnedFor, medalKey));

  static Key lockedFor(String medalKey) =>
      ValueKey((ServantMedalsListKeys, #lockedFor, medalKey));
}
