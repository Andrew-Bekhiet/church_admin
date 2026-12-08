import 'package:church_admin/church_admin.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's tree, his week and the marks of the day he picked.
class ServantNotebookContent extends StatelessWidget {
  final ServantNotebookLoaded state;

  /// The day's tree as Khen Etfi draws it.
  final TreeInput tree;

  /// The program's name for the current level (`levels.names`).
  final String levelName;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onDaySelected;
  final void Function(String itemKey, int value) onMarkItem;

  /// Records a sacrament on the shown day.
  final ValueChanged<SacramentKind> onRecordSacrament;
  final ValueChanged<ProgressSnapshot>? onOpenProgress;

  const ServantNotebookContent({
    required this.state,
    required this.tree,
    required this.levelName,
    required this.onRefresh,
    required this.onDaySelected,
    required this.onMarkItem,
    required this.onRecordSacrament,
    this.onOpenProgress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final water = state.dayView.waterItems;
    final shownDay = CairoDay.tryParseWire(state.dayView.day);
    final dayName = shownDay?.nameFrom(state.today) ?? state.dayView.day;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 4,
          end: 16,
          bottom: 24,
        ),
        children: [
          ServantNotebookHeader(
            tree: tree,
            progress: state.dayView.progress,
            levelName: levelName,
            dayName: dayName,
            waterCount: water.length,
            waterDone: water.where((item) => item.isCompleted).length,
            watering: state.watering,
            onOpenProgress: onOpenProgress,
          ),
          ServantOfflineQueueBanner(queuedMarksCount: state.queuedMarksCount),
          if (state.weekDays.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 12),
              child: Card.outlined(
                color: ColorScheme.of(context).surfaceContainerLowest,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: ServantWeekStrip(
                    key: ServantNotebookContentKeys.weekStrip,
                    days: state.weekDays,
                    selectedDay: state.selectedDay,
                    daySemanticHint: 'اضغط لاختيار اليوم',
                    onDaySelected: onDaySelected,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 14),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : Durations.medium2,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: ServantNotebookDaySection(
                key: ValueKey(state.dayView.day),
                dayView: state.dayView,
                dayName: dayName,
                onMarkItem: onMarkItem,
                onRecordCommunion: () =>
                    onRecordSacrament(SacramentKind.communion),
                // The Core takes a confession on its own day only.
                onRecordConfession: shownDay == state.today
                    ? () => onRecordSacrament(SacramentKind.confession)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class ServantNotebookContentKeys extends WidgetKeys {
  static const Key weekStrip = ValueKey(
    (ServantNotebookContentKeys, #weekStrip),
  );
}
