import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_symbols_icons/material_symbols_icons.dart';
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

  static const double _threeLinesHeight = 61;

  static const double kCardExtent = 78;

  final MeetingRosterEntry entry;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final ValueChanged<TimeOfDay> onChangeAttendanceTime;
  final bool removeEndPadding;

  /// Drawn only where the text size lets a third line fit in [kCardExtent], and
  /// always read out.
  final String? severalServedStudyYearsLabel;

  const AttendancePersonCard({
    required this.entry,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    this.removeEndPadding = false,
    this.severalServedStudyYearsLabel,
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

    final minTileHeight =
        kCardExtent - _cardMargin.vertical - _contentPadding.vertical;
    final thirdLineFits =
        MediaQuery.textScalerOf(context).scale(1) * _threeLinesHeight <=
        minTileHeight;
    final thirdLine = thirdLineFits ? severalServedStudyYearsLabel : null;

    return Card(
      margin: _cardMargin.copyWith(end: removeEndPadding ? 0 : null),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: ListTile(
        minTileHeight: minTileHeight,
        minVerticalPadding: thirdLine == null ? null : 0,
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
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: thirdLineFits ? null : severalServedStudyYearsLabel,
              child: AttendancePersonTrackRecordLine(
                analysis: entry.personAttendanceAnalysis,
                staleWeeks: _staleWeeks,
              ),
            ),
            if (thirdLine != null)
              Row(
                key: AttendancePersonCardKeys.severalServedStudyYears,
                spacing: 4,
                children: [
                  Icon(
                    Symbols.school,
                    size: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  Expanded(
                    child: Text(
                      thirdLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextTheme.of(context).bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (recordsKodas) AttendanceKodasToggle(person: entry.person),
            AttendanceLabelledToggle(
              key: AttendancePersonCardKeys.attendanceToggle,
              selected: present,
              label: switch (attendanceTime) {
                final time? => DateFormat.jm('ar').format(time),
                null => 'حضور',
              },
              semanticsLabel: 'حضور ${entry.person.name}',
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
  static const Key attendanceToggle = ValueKey((
    AttendancePersonCardKeys,
    #attendanceToggle,
  ));
  static const Key severalServedStudyYears = ValueKey((
    AttendancePersonCardKeys,
    #severalServedStudyYears,
  ));
  static Key entry(String personId, {required bool asServant}) =>
      ValueKey((AttendancePersonCardKeys, #entry, personId, asServant));
}
