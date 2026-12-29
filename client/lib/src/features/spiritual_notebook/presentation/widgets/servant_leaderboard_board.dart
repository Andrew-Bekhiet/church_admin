import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_podium_entry.dart';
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
    final texts = Translations.of(context).notebookClass;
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
          texts.leaderboard.everyone,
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
                  label: texts.leaderboard.entrySemantics(
                    rank: entry.rank,
                    name: entry.name,
                    points: texts.leaderboard.points(points: entry.points),
                  ),
                  hint: texts.leaderboard.rowHint,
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
