import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceRosterRow extends StatelessWidget {
  static const String _openDetailsHint = 'فتح البيانات';

  final MeetingRosterEntry entry;
  final bool removeEndPadding;

  const AttendanceRosterRow({
    required this.entry,
    this.removeEndPadding = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
        onTapHint: _openDetailsHint,
        communion: communionToggle,
        presence: presenceMark,
      ),

      AttendanceRecordingMode.viewingOldDay => (
        onTap: () => _openDetails(context),
        onTapHint: _openDetailsHint,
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
