import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantProgressSheet extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required ProgressSnapshot progress,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => ServantProgressSheet(progress: progress),
  );

  final ProgressSnapshot progress;

  const ServantProgressSheet({required this.progress, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final progressRatio = progress.daysNeeded > 0
        ? (progress.completeDays / progress.daysNeeded).clamp(0.0, 1.0)
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('شجرتي ومستوايا', style: textTheme.titleLarge),
          ServantTreeStatusCard(
            key: ServantProgressSheetKeys.treeCard,
            tree: progress.tree,
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ServantStatCard(
                  key: ServantProgressSheetKeys.streakStat,
                  value: '${progress.streak}',
                  label: 'سلسلة الأيام',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  key: ServantProgressSheetKeys.longestStreakStat,
                  value: '${progress.longestStreak}',
                  label: 'أطول سلسلة',
                ),
              ),
            ],
          ),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    'المستوى ${progress.level} · الجزء ${progress.part}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${progress.completeDays} من ${progress.daysNeeded} يوم مكتمل',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Semantics(
                    label:
                        'تقدم المستوى: ${progress.completeDays} من ${progress.daysNeeded} يوم مكتمل',
                    child: LinearProgressIndicator(
                      key: ServantProgressSheetKeys.levelProgressBar,
                      value: progressRatio,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class ServantProgressSheetKeys extends WidgetKeys {
  static const Key treeCard = ValueKey((ServantProgressSheetKeys, #treeCard));
  static const Key levelProgressBar = ValueKey(
    (ServantProgressSheetKeys, #levelProgressBar),
  );
  static const Key streakStat = ValueKey(
    (ServantProgressSheetKeys, #streakStat),
  );
  static const Key longestStreakStat = ValueKey(
    (ServantProgressSheetKeys, #longestStreakStat),
  );
}
