import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_day_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_offline_queue_banner.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's tree, his week and the marks of the day he picked.
class ServantNotebookContent extends StatelessWidget {
  final ServantNotebookLoaded state;

  /// The day's tree as Khen Etfi draws it.
  final TreeInput tree;

  /// The program's name for the current level (`levels.names`).
  final String levelName;

  /// Loads a day: the one picked in the week, or the shown one again on a
  /// pull to refresh.
  final Future<void> Function(String day) onLoadDay;
  final void Function(String itemKey, int value) onMarkItem;

  /// Records a sacrament on the shown day.
  final ValueChanged<SacramentKind> onRecordSacrament;
  final ValueChanged<ProgressSnapshot>? onOpenProgress;
  final ValueChanged<DayItem>? onOpenQuestion;
  final Set<String> waitingQuestions;

  /// The sacrament being recorded, if one is.
  final SacramentKind? recording;

  const ServantNotebookContent({
    required this.state,
    required this.tree,
    required this.levelName,
    required this.onLoadDay,
    required this.onMarkItem,
    required this.onRecordSacrament,
    this.waitingQuestions = const {},
    this.onOpenProgress,
    this.onOpenQuestion,
    this.recording,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final shownDay = CairoDay.tryParseWire(state.dayView.day);
    final dayName = shownDay?.nameIn(texts, state.today) ?? state.dayView.day;

    return RefreshIndicator(
      onRefresh: () => onLoadDay(state.selectedDay),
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
            water: state.dayView.waterItems,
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
                    busyDay:
                        state is ServantNotebookReloading &&
                            !state.showsPickedDay
                        ? state.selectedDay
                        : null,
                    daySemanticHint: texts.notebookDay.weekStrip.selectHint,
                    onDaySelected: (day) => unawaited(onLoadDay(day)),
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
                onOpenQuestion: onOpenQuestion,
                waitingQuestions: waitingQuestions,
                recording: recording,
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
