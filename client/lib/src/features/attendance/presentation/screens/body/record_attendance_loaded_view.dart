import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/load_failed_view.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_flat_roster.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_grouped_roster.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_app_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_letter_gutter.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_summary_bar.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_rights.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RecordAttendanceLoadedView extends ConsumerStatefulWidget {
  final RecordAttendanceLoaded state;

  const RecordAttendanceLoadedView({required this.state, super.key});

  @override
  ConsumerState<RecordAttendanceLoadedView> createState() =>
      _RecordAttendanceLoadedViewState();
}

class _RecordAttendanceLoadedViewState
    extends ConsumerState<RecordAttendanceLoadedView> {
  static void _jumpToLetter(ScrollController controller, int index) {
    if (index < 0 || !controller.hasClients) return;

    final target = (index * AttendancePersonCard.kCardExtent).clamp(
      0.0,
      controller.position.maxScrollExtent,
    );

    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  final Map<_RosterScrollOffsetKey, double> _savedOffsets = {};

  ScrollController? _innerController;

  @override
  void didUpdateWidget(RecordAttendanceLoadedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldKey = _rosterKeyFor(oldWidget.state);
    final newKey = _rosterKeyFor(widget.state);

    if (oldKey == newKey) return;

    if (_innerController case final controller? when controller.hasClients) {
      _savedOffsets[oldKey] = controller.offset;
    }

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _maybeUpdateControllerOffset(newKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance;
    final cubit = context.read<RecordAttendanceCubit>();
    final state = widget.state;
    final showGutter =
        state.grouping == AttendanceGrouping.none &&
        (state.sort is AttendanceSortingByTime ||
            state.sort is AttendanceSortingByName);

    return NestedScrollView(
      floatHeaderSlivers: true,
      headerSliverBuilder: (_, _) => [
        AttendanceAppBar(
          meeting: state.meeting,
          selectedDate: state.selectedDate,
          audienceView: state.audienceView,
          sorting: state.sort,
          grouping: state.grouping,
          streakWindowDays: state.streakWindowDays,
          canToggleAudience: state.canToggleAudience,
          canExportAttendance: AttendanceExportRights.resolve(
            user: ref.read(authBlocProvider).currentUserData,
            meeting: state.meeting,
          ).canExport,
          canChangeKodasVisibility: state.canChangeKodasVisibility,
          recordedDays: state.recordedDays,
          mode: state.mode,
          onOldDayEditingChanged: _changeOldDayEditing,
        ),
      ],
      body: Builder(
        builder: (context) {
          final controller = PrimaryScrollController.of(context);
          _innerController = controller;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    AttendanceSummaryBar(
                      presentCount: state.presentCount,
                      absentCount: state.absentCount,
                      totalCount: state.eligibleCount ?? 0,
                      filter: state.presenceFilter,
                      onFilterTapped: cubit.togglePresenceFilter,
                    ),
                    switch (state.rosterStatus) {
                      RosterStatus.loading => const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      ),

                      RosterStatus.error => SliverFillRemaining(
                        child: LoadFailedView(
                          message: texts.loadedView.loadFailed,
                          onRetry: () => cubit
                            ..trackForCurrentMeeting(AttendanceRetry.new)
                            ..retry(),
                        ),
                      ),

                      RosterStatus.ready when state.entries.isEmpty =>
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(texts.loadedView.noPersons),
                          ),
                        ),

                      RosterStatus.ready => switch (state.grouping) {
                        AttendanceGrouping.none => AttendanceFlatRoster(
                          removeEndPadding: showGutter,
                          entries: state.entries,
                        ),
                        AttendanceGrouping.studyYear => AttendanceGroupedRoster(
                          sections: state.sections,
                          wholeScope: state.meeting.wholeScope,
                          isSearching: state.isSearching,
                        ),
                      },
                    },

                    if (state.rosterStatus == RosterStatus.ready &&
                        state.entries.isNotEmpty)
                      const SliverToBoxAdapter(child: SizedBox(height: 88)),
                  ],
                ),
              ),
              if (showGutter && state.rosterStatus == RosterStatus.ready)
                SafeArea(
                  child: AttendanceLetterGutter(
                    letters: state.gutterLetters,
                    onLetterSelected: (letter) => _jumpToLetter(
                      controller,
                      cubit.indexForLetter(letter),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _changeOldDayEditing(bool isOn) {
    final cubit = context.read<RecordAttendanceCubit>()
      ..changeOldDayEditing(isOn: isOn);
    final isEditingOldDay = switch (cubit.state) {
      RecordAttendanceLoaded(:final mode) =>
        mode == AttendanceRecordingMode.editingOldDay,
      RecordAttendanceLoading() => false,
    };
    if (!isEditingOldDay) return;

    scaffoldMessenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          key: RecordAttendanceLoadedViewKeys.oldDayEditingConfirmation,
          content: Text(
            Translations.of(context).attendance.loadedView.oldDayEditingStarted,
          ),
        ),
      );
  }

  _RosterScrollOffsetKey _rosterKeyFor(RecordAttendanceLoaded s) => (
    s.meeting.id,
    s.selectedDate,
    s.audienceView,
    s.presenceFilter,
    s.grouping,
  );

  // PageStorageKey is broken here: _NestedScrollPosition.restoreScrollOffset
  // is gated on canScrollBody (false while the floating app bar is visible),
  // and the constructor calls saveScrollOffset() right after correctPixels(0),
  // overwriting any stored value. Use PageStorageKey once
  // https://github.com/flutter/flutter/issues/159123 is fixed.
  //
  // jumpTo is also wrong here: it goes through coordinator.jumpTo, which moves
  // BOTH inner and outer via unnestOffset/nestOffset, scrolling the app bar
  // away on every restore. Use position.correctBy on the inner position only.
  void _maybeUpdateControllerOffset(_RosterScrollOffsetKey key) {
    final controller = _innerController;
    if (!mounted || controller == null || !controller.hasClients) return;

    final position = controller.position;
    final target = (_savedOffsets[key] ?? 0.0).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (position.pixels == target) return;

    setState(() => position.correctBy(target - position.pixels));
  }
}

typedef _RosterScrollOffsetKey = (
  String meetingId,
  DateTime selectedDate,
  AttendanceRosterAudienceView view,
  AttendancePresenceFilter filter,
  AttendanceGrouping grouping,
);

abstract final class RecordAttendanceLoadedViewKeys extends WidgetKeys {
  static const Key oldDayEditingConfirmation = ValueKey((
    RecordAttendanceLoadedViewKeys,
    #oldDayEditingConfirmation,
  ));
}
