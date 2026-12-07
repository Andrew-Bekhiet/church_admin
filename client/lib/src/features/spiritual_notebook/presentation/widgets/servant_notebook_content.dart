import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookContent extends StatelessWidget {
  final CoreProfile profile;
  final ServantNotebookLoaded state;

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
          ServantNotebookHeader(
            displayName: profile.displayName,
            onOpenOwnRule: onOpenOwnRule,
            onOpenMedals: () => onOpenMedals(state.medals),
          ),
          ServantOfflineQueueBanner(queuedMarksCount: state.queuedMarksCount),
          const SizedBox(height: 12),
          ServantProgressStats(
            progress: state.dayView.progress,
            levelName: levelName,
            onOpenProgress: onOpenProgress,
          ),
          if (state.weekDays.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(10),
                child: ServantWeekStrip(
                  key: ServantNotebookScreenKeys.weekStrip,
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
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Durations.medium2,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: ServantNotebookDaySection(
              key: ValueKey(state.dayView.day),
              dayView: state.dayView,
              onMarkItem: onMarkItem,
              onRecordCommunion: onRecordCommunion,
              onRecordConfession: onRecordConfession,
            ),
          ),
        ],
      ),
    );
  }
}
