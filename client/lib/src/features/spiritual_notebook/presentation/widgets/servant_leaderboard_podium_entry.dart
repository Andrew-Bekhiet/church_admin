import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One of the first three of a points board.
class ServantLeaderboardPodiumEntry extends StatelessWidget {
  final LeaderboardEntry entry;
  final VoidCallback onTap;

  const ServantLeaderboardPodiumEntry({
    required this.entry,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookClass;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final isFirst = entry.rank == 1;

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: texts.leaderboard.entrySemantics(
        rank: entry.rank.inArabicDigits,
        name: entry.name,
        points: entry.points.inArabicDigits,
      ),
      hint: texts.leaderboard.rowHint,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(4),
            child: Column(
              spacing: 6,
              children: [
                CircleAvatar(
                  radius: isFirst ? 28 : 22,
                  // The theme's onPrimary is white on a light tan primary
                  // and does not read: the container pair does.
                  backgroundColor: isFirst
                      ? notebookColors.warning
                      : colorScheme.primaryContainer,
                  foregroundColor: isFirst
                      ? notebookColors.onWarning
                      : colorScheme.onPrimaryContainer,
                  child: Text(entry.rank.inArabicDigits),
                ),
                Text(
                  entry.name,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  texts.leaderboard.points(points: entry.points.inArabicDigits),
                  style: textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
