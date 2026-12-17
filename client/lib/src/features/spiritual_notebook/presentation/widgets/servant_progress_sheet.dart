import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantProgressSheet extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required ProgressSnapshot progress,
    List<ProgramTreeStageDef> treeStages = const [],
    String? levelName,
    ProgramStreakDef? streak,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => ServantProgressSheet(
      progress: progress,
      treeStages: treeStages,
      levelName: levelName,
      streak: streak,
    ),
  );

  final ProgressSnapshot progress;

  /// The program's tree stages (`tree.stages`).
  final List<ProgramTreeStageDef> treeStages;

  /// The program's name for [ProgressSnapshot.level] (`levels.names`).
  final String? levelName;

  /// The program's `streak`: the next milestone and the items it counts.
  final ProgramStreakDef? streak;

  const ServantProgressSheet({
    required this.progress,
    this.treeStages = const [],
    this.levelName,
    this.streak,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final progressRatio = progress.daysNeeded > 0
        ? (progress.completeDays / progress.daysNeeded).clamp(0.0, 1.0)
        : 0.0;
    final nextMilestone = streak?.nextMilestoneAfter(progress.streak);
    final countedItems = streak?.countedItems ?? const <String>[];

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
            stages: treeStages,
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ServantStatCard(
                  key: ServantProgressSheetKeys.streakStat,
                  value: progress.streak.inArabicDigits,
                  label: 'سلسلة الأيام',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  key: ServantProgressSheetKeys.longestStreakStat,
                  value: progress.longestStreak.inArabicDigits,
                  label: 'أطول سلسلة',
                ),
              ),
            ],
          ),
          if (nextMilestone != null)
            Text(
              'الهدف الجاي: سلسلة ${nextMilestone.inArabicDigits} يوم',
              key: ServantProgressSheetKeys.nextMilestone,
              style: textTheme.bodyMedium,
            ),
          if (countedItems.isNotEmpty)
            Text(
              'بيتحسب في السلسلة: ${countedItems.map(NotebookItemCatalog.labelFor).join('، ')}',
              key: ServantProgressSheetKeys.countedItems,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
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
                    '${levelName ?? 'المستوى ${progress.level.inArabicDigits}'}، الجزء ${progress.part.inArabicDigits}',
                    key: ServantProgressSheetKeys.levelTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${progress.completeDays.inArabicDigits} من ${progress.daysNeeded.inArabicDigits} يوم مكتمل',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Semantics(
                    label:
                        'تقدم المستوى: ${progress.completeDays.inArabicDigits} من ${progress.daysNeeded.inArabicDigits} يوم مكتمل',
                    child: ServantCardProgressBar(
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
  static const Key levelTitle = ValueKey(
    (ServantProgressSheetKeys, #levelTitle),
  );
  static const Key nextMilestone = ValueKey(
    (ServantProgressSheetKeys, #nextMilestone),
  );
  static const Key countedItems = ValueKey(
    (ServantProgressSheetKeys, #countedItems),
  );
}
