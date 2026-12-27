import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_streak_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_card_progress_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_tree_status_card.dart';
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
    builder: (_) => ServantProgressSheet(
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
    final texts = Translations.of(context);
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
          Text(
            texts.notebookDay.progressSheet.title,
            style: textTheme.titleLarge,
          ),
          ServantTreeStatusCard(
            key: ServantProgressSheetKeys.treeCard,
            tree: progress.tree,
            stages: treeStages,
          ),
          ServantStatCardRow(
            cards: [
              ServantStatCard(
                key: ServantProgressSheetKeys.streakStat,
                value: progress.streak.inArabicDigits,
                label: texts.notebookDay.progressSheet.streak,
              ),
              ServantStatCard(
                key: ServantProgressSheetKeys.longestStreakStat,
                value: progress.longestStreak.inArabicDigits,
                label: texts.notebookDay.progressSheet.longestStreak,
              ),
            ],
          ),
          if (nextMilestone != null)
            Text(
              texts.notebookDay.progressSheet.nextMilestone(
                days: nextMilestone.inArabicDigits,
              ),
              key: ServantProgressSheetKeys.nextMilestone,
              style: textTheme.bodyMedium,
            ),
          if (countedItems.isNotEmpty)
            Text(
              texts.notebookDay.progressSheet.countedItems(
                items: countedItems
                    .map(NotebookItemCatalog.labelFor)
                    .join(texts.notebook.listSeparator),
              ),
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
                    texts.notebookDay.progressSheet.levelAndPart(
                      levelName:
                          levelName ??
                          texts.notebook.level(
                            level: progress.level.inArabicDigits,
                          ),
                      part: progress.part.inArabicDigits,
                    ),
                    key: ServantProgressSheetKeys.levelTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    texts.notebookDay.progressSheet.completeDays(
                      done: progress.completeDays.inArabicDigits,
                      needed: progress.daysNeeded.inArabicDigits,
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Semantics(
                    label: texts.notebookDay.progressSheet
                        .levelProgressSemantics(
                          done: progress.completeDays.inArabicDigits,
                          needed: progress.daysNeeded.inArabicDigits,
                        ),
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
