import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantLeaderboardBoard extends StatelessWidget {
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
    final notebookColors = ServantNotebookColors.of(context);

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
                for (final entry in data.items.take(3))
                  Expanded(
                    child: Semantics(
                      container: true,
                      button: true,
                      label:
                          'المركز ${entry.rank}، ${entry.name}، ${entry.points} نقطة',
                      hint: 'اضغط لعرض تفاصيل النقط',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onEntryTap(entry),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(4),
                            child: Column(
                              spacing: 6,
                              children: [
                                CircleAvatar(
                                  radius: entry.rank == 1 ? 28 : 22,
                                  backgroundColor: entry.rank == 1
                                      ? notebookColors.warning
                                      : colorScheme.primary,
                                  foregroundColor: entry.rank == 1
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
                                Text(
                                  '${entry.points} نقطة',
                                  style: textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < data.items.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                Semantics(
                  container: true,
                  button: true,
                  label:
                      'المركز ${data.items[i].rank}، ${data.items[i].name}، ${data.items[i].points} نقطة',
                  hint: 'اضغط لعرض تفاصيل النقط',
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${data.items[i].rank}')),
                    title: Text(data.items[i].name),
                    trailing: Text(
                      '${data.items[i].points}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => onEntryTap(data.items[i]),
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
