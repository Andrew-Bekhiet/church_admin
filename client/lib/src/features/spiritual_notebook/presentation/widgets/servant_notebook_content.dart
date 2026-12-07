import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookContent extends StatelessWidget {
  final CoreProfile profile;
  final ServantNotebookState state;

  /// The program's name for the current level (`levels.names`).
  final String? levelName;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenOwnRule;
  final ValueChanged<MedalCollection> onOpenMedals;
  final ValueChanged<String> onDaySelected;
  final void Function(String itemKey, int value) onMarkItem;
  final VoidCallback onRecordCommunion;
  final VoidCallback onRecordConfession;
  final ValueChanged<ProgressSnapshot>? onOpenProgress;

  const ServantNotebookContent({
    required this.profile,
    required this.state,
    required this.onRefresh,
    required this.onOpenOwnRule,
    required this.onOpenMedals,
    required this.onDaySelected,
    required this.onMarkItem,
    required this.onRecordCommunion,
    required this.onRecordConfession,
    this.levelName,
    this.onOpenProgress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final dayView = state.dayView;
    final progress = dayView?.progress;
    final medals = state.medals;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      'نوتتي',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      profile.displayName,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                key: ServantNotebookScreenKeys.ownRuleButton,
                tooltip: 'قانوني الروحي',
                icon: const Icon(Symbols.assignment),
                onPressed: onOpenOwnRule,
              ),
              if (medals != null)
                IconButton.filledTonal(
                  key: ServantNotebookScreenKeys.medalsButton,
                  tooltip: 'أوسمتي',
                  icon: const Icon(Symbols.workspace_premium),
                  onPressed: () => onOpenMedals(medals),
                ),
            ],
          ),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: state.queuedMarksCount > 0
                ? Padding(
                    key: ServantNotebookScreenKeys.offlineQueueBanner,
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Card.filled(
                        color: notebookColors.warningContainer,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(10),
                          child: Text(
                            'فيه ${state.queuedMarksCount} علامة محفوظة وهتتبعت أول ما النت يرجع',
                            style: textTheme.bodySmall?.copyWith(
                              color: notebookColors.onWarningContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('no_queued_marks')),
          ),
          const SizedBox(height: 12),
          if (progress != null)
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: ServantStatCard(
                    value: '${progress.streak}',
                    label: 'سلسلة الأيام',
                  ),
                ),
                Expanded(
                  child: ServantStatCard(
                    key: ServantNotebookScreenKeys.levelStat,
                    value: levelName ?? 'المستوى ${progress.level}',
                    label:
                        'الجزء ${progress.part} · ${progress.completeDays}/${progress.daysNeeded} يوم',
                    semanticHint: 'اضغط لعرض تفاصيل شجرتك ومستواك',
                    onTap: onOpenProgress != null
                        ? () => onOpenProgress?.call(progress)
                        : null,
                  ),
                ),
                Expanded(
                  child: ServantStatCard(
                    value: NotebookItemCatalog.treeShapeLabel(
                      progress.tree.shape,
                    ),
                    label: progress.tree.thirst.state.arabicLabel,
                    semanticHint: 'اضغط لعرض تفاصيل شجرتك ومستواك',
                    onTap: onOpenProgress != null
                        ? () => onOpenProgress?.call(progress)
                        : null,
                  ),
                ),
              ],
            ),
          if (state.weekDays.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(10),
                child: ServantWeekStrip(
                  days: state.weekDays,
                  selectedDay: state.selectedDay,
                  daySemanticHint: 'اضغط لاختيار اليوم',
                  onDaySelected: onDaySelected,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: state.isLoading && dayView == null
                ? const Padding(
                    key: ValueKey('loading'),
                    padding: EdgeInsetsDirectional.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : dayView == null
                ? CoreStatusView(
                    key: const ValueKey('error'),
                    icon: Symbols.error_outline,
                    title: 'تعذر تحميل النوتة',
                    subtitle: state.loadError ?? 'جرّب تاني.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: onRefresh,
                  )
                : Column(
                    key: ValueKey('day_${dayView.day}'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'علامات يوم ${dayView.day}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ServantNotebookDayCard(
                        dayView: dayView,
                        onMarkItem: onMarkItem,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: ServantNotebookScreenKeys.communionButton,
                              onPressed: onRecordCommunion,
                              icon: const Icon(Symbols.church),
                              label: const Text('اتناولت النهارده'),
                            ),
                          ),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: ServantNotebookScreenKeys.confessionButton,
                              onPressed: onRecordConfession,
                              icon: const Icon(Symbols.favorite),
                              label: const Text('اعترفت النهارده'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
