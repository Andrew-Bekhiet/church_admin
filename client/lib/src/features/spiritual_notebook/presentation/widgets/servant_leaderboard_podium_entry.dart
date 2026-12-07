import 'package:church_admin/church_admin.dart';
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
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final isFirst = entry.rank == 1;

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: 'المركز ${entry.rank}، ${entry.name}، ${entry.points} نقطة',
      hint: 'اضغط لعرض تفاصيل النقط',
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
                  backgroundColor: isFirst
                      ? notebookColors.warning
                      : colorScheme.primary,
                  foregroundColor: isFirst
                      ? notebookColors.onWarning
                      : colorScheme.onPrimary,
                  child: Text('${entry.rank}'),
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
                Text('${entry.points} نقطة', style: textTheme.labelMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
