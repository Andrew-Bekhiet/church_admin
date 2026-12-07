import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A points board: the first three on a podium, then everyone in order.
class ServantLeaderboardBoard extends StatelessWidget {
  static const _podiumSize = 3;

  final LeaderboardData data;
  final ValueChanged<LeaderboardEntry> onEntryTap;

  const ServantLeaderboardBoard({
    required this.data,
    required this.onEntryTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card.filled(
          color: colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (index, entry)
                    in data.items.take(_podiumSize).indexed)
                  Expanded(
                    child: ServantLeaderboardPodiumEntry(
                      key: ServantLeaderboardBoardKeys.podiumFor(index),
                      entry: entry,
                      onTap: () => onEntryTap(entry),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'مشوار الكل',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card.outlined(
          color: colorScheme.surfaceContainerLowest,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, entry) in data.items.indexed) ...[
                if (index > 0) const Divider(height: 1),
                Semantics(
                  container: true,
                  button: true,
                  label:
                      'المركز ${entry.rank.inArabicDigits}، ${entry.name}، '
                      '${entry.points.inArabicDigits} نقطة',
                  hint: 'اضغط لعرض تفاصيل النقط',
                  child: ListTile(
                    key: ServantLeaderboardBoardKeys.rowFor(index),
                    leading: CircleAvatar(
                      child: Text(entry.rank.inArabicDigits),
                    ),
                    title: Text(entry.name),
                    trailing: Text(
                      entry.points.inArabicDigits,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => onEntryTap(entry),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

abstract final class ServantLeaderboardBoardKeys extends WidgetKeys {
  /// The [position]th entry on the podium (0 is first).
  static Key podiumFor(int position) =>
      ValueKey((ServantLeaderboardBoardKeys, #podiumFor, position));

  /// The [position]th entry of the full list (0 is first).
  static Key rowFor(int position) =>
      ValueKey((ServantLeaderboardBoardKeys, #rowFor, position));
}
