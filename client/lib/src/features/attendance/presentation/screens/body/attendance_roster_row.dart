import 'dart:async';

import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_kodas_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_marked_notification.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_presence_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_communion_mark.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_presence_mark.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceRosterRow extends StatelessWidget {
  final MeetingRosterEntry entry;
  final bool removeEndPadding;
  final String? severalServedStudyYearsLabel;

  const AttendanceRosterRow({
    required this.entry,
    this.removeEndPadding = false,
    this.severalServedStudyYearsLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance;
    final person = entry.person;
    final (mode, haveDayRecordsArrived) = context
        .select<RecordAttendanceCubit, (AttendanceRecordingMode, bool)>(
          (cubit) => switch (cubit.state) {
            RecordAttendanceLoaded(:final mode, :final haveDayRecordsArrived) =>
              (mode, haveDayRecordsArrived),
            RecordAttendanceLoading() => (
              AttendanceRecordingMode.withoutRight,
              false,
            ),
          },
        );
    final (isCommunionShown, tookCommunion) = context
        .select<RecordKodasCubit, (bool, bool?)>(
          (cubit) => switch (cubit.state) {
            final RecordKodasReady ready => (true, ready.tookKodas(person.id)),
            RecordKodasLoading() => (true, null),
            RecordKodasHidden() => (false, null),
          },
        );

    final communionKey = AttendancePersonCardKeys.communionFor(person.id);
    final communionToggle = AttendanceKodasToggle(
      key: communionKey,
      person: person,
      tookCommunion: tookCommunion,
      onToggle: () => _toggleCommunion(context),
    );
    final presenceMark = AttendanceViewOnlyPresenceMark(
      haveDayRecordsArrived: haveDayRecordsArrived,
      attendanceTime: entry.attendanceTime,
    );

    final (
      :VoidCallback onTap,
      :String? onTapHint,
      :Widget communion,
      :Widget presence,
    ) = switch (mode) {
      AttendanceRecordingMode.recording ||
      AttendanceRecordingMode.editingOldDay => (
        onTap: () => _toggleAttendance(context),
        onTapHint: null,
        communion: communionToggle,
        presence: AttendancePresenceToggle(
          entry: entry,
          onToggle: () => _toggleAttendance(context),
          onChangeAttendanceTime: () => _changeAttendanceTime(context),
        ),
      ),

      AttendanceRecordingMode.withoutRight => (
        onTap: () => _openDetails(context),
        onTapHint: texts.rosterRow.openDetailsHint,
        communion: communionToggle,
        presence: presenceMark,
      ),

      AttendanceRecordingMode.viewingOldDay => (
        onTap: () => _openDetails(context),
        onTapHint: texts.rosterRow.openDetailsHint,
        communion: AttendanceViewOnlyCommunionMark(
          key: communionKey,
          tookCommunion: tookCommunion,
        ),
        presence: presenceMark,
      ),
    };

    return AttendancePersonCard(
      key: AttendancePersonCardKeys.entry(
        person.id,
        asServant: entry.asServant,
      ),
      entry: entry,
      onTap: onTap,
      onTapHint: onTapHint,
      onLongPress: () => _openDetails(context),
      removeEndPadding: removeEndPadding,
      severalServedStudyYearsLabel: severalServedStudyYearsLabel,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [if (isCommunionShown) communion, presence],
      ),
    );
  }

  void _toggleAttendance(BuildContext context) {
    unawaited(context.read<RecordAttendanceCubit>().toggleAttendance(entry));
    const AttendanceMarkedNotification().dispatch(context);
  }

  void _toggleCommunion(BuildContext context) {
    unawaited(context.read<RecordKodasCubit>().toggleKodas(entry.person));
    const AttendanceMarkedNotification().dispatch(context);
  }

  void _openDetails(BuildContext context) {
    final person = entry.person;
    context.read<RecordAttendanceCubit>().trackForCurrentMeeting(
      (meeting) => AttendancePersonProfileOpen(meeting, personId: person.id),
    );
    unawaited(ViewPersonRoute(id: person.id, person: person).push(context));
  }

  Future<void> _changeAttendanceTime(BuildContext context) async {
    final attendanceTime = entry.attendanceTime;
    if (attendanceTime == null) return;

    final cubit = context.read<RecordAttendanceCubit>();
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(attendanceTime),
    );
    if (pickedTime == null) return;

    await cubit.updateEntryAttendanceTime(entry, pickedTime);
  }
}
