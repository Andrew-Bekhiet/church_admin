import 'dart:async';

import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_check_icon.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_kodas_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_marked_notification.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_track_record_line.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

class AttendancePersonCard extends StatelessWidget {
  static const int _staleWeeks = 3;

  static const double _cardVerticalMargin = 1.5;
  static const double _cardVerticalPadding = 6;
  static const EdgeInsetsDirectional _cardMargin =
      EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: _cardVerticalMargin,
      );
  static const EdgeInsets _contentPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: _cardVerticalPadding,
  );

  static const double kCardExtent = 78;

  final MeetingRosterEntry entry;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final ValueChanged<TimeOfDay> onChangeAttendanceTime;
  final bool removeEndPadding;

  const AttendancePersonCard({
    required this.entry,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    this.removeEndPadding = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance;
    final colorScheme = ColorScheme.of(context);
    final present = entry.attended;
    final attendanceTime = present ? entry.attendance?.datetime : null;
    final recordsKodas = context.select<RecordKodasCubit, bool>(
      (cubit) => cubit.state.isVisible,
    );

    final minTileHeight =
        kCardExtent - _cardMargin.vertical - _contentPadding.vertical;

    return Card(
      margin: _cardMargin.copyWith(end: removeEndPadding ? 0 : null),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: ListTile(
        minTileHeight: minTileHeight,
        contentPadding: _contentPadding,
        onTap: () => _toggle(context),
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
            if (recordsKodas) AttendanceKodasToggle(person: entry.person),
            AttendanceLabelledToggle(
              selected: present,
              label: switch (attendanceTime) {
                final time? => DateFormat.jm('ar').format(time),
                null => texts.personCard.label,
              },
              semanticsLabel: texts.personCard.semantics(
                name: entry.person.name,
              ),
              icon: const AttendanceCheckIcon(),
              fillColor: colorScheme.inverseSurface,
              iconColor: colorScheme.onInverseSurface,
              selectedLabelColor: colorScheme.onSurface,
              onTap: () => _toggle(context),
              onLongPress: present
                  ? () => _changeAttendanceTime(context)
                  : null,
            ),
          ],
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
      ValueKey((AttendancePersonCardKeys, #entry, personId, asServant));
}
