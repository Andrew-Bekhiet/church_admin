import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

class AttendancePersonCard extends StatelessWidget {
  static const int _staleWeeks = 3;

  static const double _cardVerticalMargin = 1.5;
  static const double _cardVerticalPadding = 6;

  static const double kCardExtent = 78;

  final MeetingRosterEntry entry;
  final AttendanceRecordingMode mode;
  final bool haveDayRecordsArrived;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final ValueChanged<TimeOfDay> onChangeAttendanceTime;
  final bool removeEndPadding;

  const AttendancePersonCard({
    required this.entry,
    required this.mode,
    required this.haveDayRecordsArrived,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    this.removeEndPadding = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final present = entry.attended;
    final attendanceTime = present ? entry.attendance?.datetime : null;
    final recordsKodas = context.select<RecordKodasCubit, bool>(
      (cubit) => cubit.state.isVisible,
    );
    final tookCommunionOrNullWhileLoading = context
        .select<RecordKodasCubit, bool?>(
          (cubit) => switch (cubit.state) {
            final RecordKodasReady ready => ready.tookKodas(entry.person.id),
            RecordKodasLoading() || RecordKodasHidden() => null,
          },
        );
    final formattedTime = switch (attendanceTime) {
      final time? => DateFormat.jm('ar').format(time),
      null => null,
    };

    const minTileHeight =
        kCardExtent - _cardVerticalMargin * 2 - _cardVerticalPadding * 2;

    return Card(
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: _cardVerticalMargin,
      ).copyWith(end: removeEndPadding ? 0 : null),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Semantics(
        onTapHint: mode.canRecordAttendance ? null : 'فتح البيانات',
        child: ListTile(
          minTileHeight: minTileHeight,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: _cardVerticalPadding,
          ),
          onTap: () => mode.canRecordAttendance
              ? _toggle(context)
              : _openDetails(context),
          onLongPress: () => _openDetails(context),
          leading: ImageObjectWidget(entry.person, size: 44),
          horizontalTitleGap: 10,
          title: Text(
            entry.person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: AttendancePersonTrackRecordLine(
            analysis: entry.personAttendanceAnalysis,
            staleWeeks: _staleWeeks,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (recordsKodas)
                if (mode.canRecordCommunion)
                  AttendanceKodasToggle(
                    key: AttendancePersonCardKeys.communionFor(entry.person.id),
                    person: entry.person,
                    tookCommunionOrNullWhileLoading:
                        tookCommunionOrNullWhileLoading,
                  )
                else
                  AttendanceViewOnlyCommunionMark(
                    key: AttendancePersonCardKeys.communionFor(entry.person.id),
                    tookCommunionOrNullWhileLoading:
                        tookCommunionOrNullWhileLoading,
                  ),
              if (mode.canRecordAttendance)
                AttendanceLabelledToggle(
                  selected: present,
                  label: formattedTime ?? 'حضور',
                  semanticsLabel: 'حضور ${entry.person.name}',
                  icon: const AttendanceCheckIcon(),
                  fillColor: colorScheme.inverseSurface,
                  iconColor: colorScheme.onInverseSurface,
                  selectedLabelColor: colorScheme.onSurface,
                  onTap: () => _toggle(context),
                  onLongPress: present
                      ? () => _changeAttendanceTime(context)
                      : null,
                )
              else if (!haveDayRecordsArrived)
                const SizedBox(width: AttendanceLabelledToggle.totalWidth)
              else
                AttendanceViewOnlyMark(
                  iconWhenMarked: present ? const AttendanceCheckIcon() : null,
                  iconColor: colorScheme.onSurface,
                  label: formattedTime ?? 'غائب',
                  semanticsLabel: formattedTime == null
                      ? 'غائب'
                      : 'حاضر، $formattedTime',
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggle(BuildContext context) {
    onToggle(entry);
    const AttendanceMarkedNotification().dispatch(context);
  }

  void _openDetails(BuildContext context) {
    context.read<RecordAttendanceCubit>().trackForCurrentMeeting(
      (meeting) =>
          AttendancePersonProfileOpen(meeting, personId: entry.person.id),
    );
    unawaited(
      ViewPersonRoute(id: entry.person.id, person: entry.person).push(context),
    );
  }

  Future<void> _changeAttendanceTime(BuildContext context) async {
    final attendanceDateTime = entry.attendance?.datetime;
    if (attendanceDateTime == null) return;

    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(attendanceDateTime),
    );
    if (result == null) return;

    onChangeAttendanceTime(result);
  }
}

abstract final class AttendancePersonCardKeys extends WidgetKeys {
  static Key entry(String personId, {required bool asServant}) =>
      ValueKey('Attendance Person Card $personId $asServant Key');

  static Key communionFor(String personId) =>
      ValueKey((AttendancePersonCardKeys, #communionFor, personId));
}
