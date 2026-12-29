import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/class_attendance_rate.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_grid.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_tile.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_meeting_attendance_calendar.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonMeetingAttendanceCard extends ConsumerWidget {
  static const int _absenceAlertWeeks = 2;

  final String personId;
  final PersonMeetingAttendanceAnalysis analysis;
  final DateTimeRange range;
  final bool showTime;

  String get _name => analysis.asServant
      ? t.dataAnalysis.attendanceCard.asServant(name: analysis.meeting.name)
      : analysis.meeting.name;

  String get _percentLabel =>
      '${(analysis.percent * ClassAttendanceRate.percentScale).toStringAsFixed(1).replaceAll('.0', '')}%';

  DateTime? get _absenceSince {
    final streak = analysis.absenceStreak;
    if (streak == 0) return null;

    return analysis.heldDays[analysis.heldDays.length - streak];
  }

  bool get _isLastAttendedAlerting => switch (analysis.lastAttended) {
    null => true,
    _ => switch (analysis.weeksSinceLastAttended) {
      final weeksSince? => weeksSince >= _absenceAlertWeeks,
      null => false,
    },
  };

  const PersonMeetingAttendanceCard({
    required this.personId,
    required this.analysis,
    required this.range,
    this.showTime = true,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).dataAnalysis;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final accent = analysis.meeting.color ?? colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: MeetingColorStripe(
        key: MeetingColorStripeKeys.selfFor(analysis.meeting.id),
        color: analysis.meeting.color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(_name, style: textTheme.titleLarge),
            ),
            if (analysis.heldCount == 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    texts.attendanceCard.noRecords,
                    style: textTheme.titleMedium,
                  ),
                ),
              )
            else ...[
              AttendanceKpiGrid(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  AttendanceKpiTile(
                    key: PersonMeetingAttendanceCardKeys.attendanceRate,
                    icon: const Icon(Symbols.check_circle),
                    label: texts.attendanceCard.rate,
                    value: _percentLabel,
                    caption: texts.attendanceCard.attended(
                      attended: analysis.attendedCount,
                      held: analysis.heldCount,
                    ),
                    accentColor: accent,
                    emphasized: true,
                  ),
                  switch ((analysis.attendanceStreak, analysis.absenceStreak)) {
                    (0, > 0) => AttendanceKpiTile(
                      key: PersonMeetingAttendanceCardKeys.absenceStreak,
                      icon: const Icon(Symbols.event_busy),
                      label: texts.attendanceCard.absenceStreak,
                      value: analysis.absenceStreak.toString(),
                      caption: _sinceLabel(_absenceSince),
                      accentColor: colorScheme.error,
                    ),
                    _ => AttendanceKpiTile(
                      key: PersonMeetingAttendanceCardKeys.attendanceStreak,
                      icon: const Icon(Symbols.local_fire_department),
                      label: texts.attendanceCard.currentStreak,
                      value: analysis.attendanceStreak.toString(),
                      caption: _rangeLabel(analysis.currentStreakRange),
                    ),
                  },
                  AttendanceKpiTile(
                    icon: const Icon(Symbols.trophy),
                    label: texts.attendanceCard.longestStreak,
                    value: analysis.longestStreak.toString(),
                    caption: _rangeLabel(analysis.longestStreakRange),
                  ),
                  AttendanceKpiTile(
                    icon: const Icon(Symbols.history),
                    label: texts.attendanceCard.lastAttended,
                    value:
                        analysis.lastAttended?.toDurationString() ??
                        texts.attendanceCard.neverAttended,
                    caption: switch (analysis.lastAttended) {
                      null => null,
                      final lastAttended => DateFormat(
                        'yyyy/M/d',
                        'ar',
                      ).format(lastAttended),
                    },
                    accentColor: _isLastAttendedAlerting
                        ? colorScheme.error
                        : null,
                    onTap: () {
                      final meetings = ref
                          .read(databaseServiceProvider)
                          .meetings;
                      AnalyticsService.I.track(
                        AnalysisPersonLastAttendedTap(
                          personId: personId,
                          meetingId: analysis.meeting.id,
                        ),
                      );
                      unawaited(
                        HistoryProperty.showHistoryDialog<LastRecordedByInfo>(
                          context,
                          () => _historyController(meetings),
                          showTime: showTime,
                        ),
                      );
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: PersonMeetingAttendanceCalendar(
                  analysis: analysis,
                  range: range,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  ViewableObjectListController<LastRecordedByInfo> _historyController(
    MeetingsDAO meetings,
  ) => ViewableObjectListController(
    objectsPaginatableStream: meetings.paginatePersonAttendance(
      personId: personId,
      meetingId: analysis.meeting.id,
      asServant: analysis.asServant,
    ),
  );

  String? _rangeLabel(DateTimeRange? range) {
    if (range == null) return null;

    final format = DateFormat('yyyy/M/d', 'ar');

    return t.dataAnalysis.attendanceCard.range(
      start: format.format(range.start),
      end: format.format(range.end),
    );
  }

  String? _sinceLabel(DateTime? since) {
    if (since == null) return null;

    return t.dataAnalysis.attendanceCard.since(
      date: DateFormat('yyyy/M/d', 'ar').format(since),
    );
  }
}

abstract final class PersonMeetingAttendanceCardKeys extends WidgetKeys {
  static const Key attendanceRate = ValueKey((
    PersonMeetingAttendanceCardKeys,
    #attendanceRate,
  ));
  static const Key absenceStreak = ValueKey((
    PersonMeetingAttendanceCardKeys,
    #absenceStreak,
  ));
  static const Key attendanceStreak = ValueKey((
    PersonMeetingAttendanceCardKeys,
    #attendanceStreak,
  ));
}
