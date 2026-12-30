import 'package:church_admin/src/features/data_analysis/data/models/meeting_day.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Meeting meeting(String id, String name) => Meeting(
    id: id,
    name: name,
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );

  MeetingDay makeMeetingDay(
    DateTime day, {
    int persons = 0,
    int servants = 0,
  }) => MeetingDay(
    day: day,
    personsCount: persons,
    servantsCount: servants,
    totalCount: persons + servants,
  );

  final d1 = DateTime(2026, 6);
  final d2 = DateTime(2026, 6, 8);
  final d3 = DateTime(2026, 6, 15);

  group('MeetingAttendanceSummary', () {
    test('a meeting never held has zeroed metrics', () {
      final summary = MeetingAttendanceSummary(
        meeting: const Meeting(
          id: 'm1',
          name: 'اجتماع',
          audience: MeetingAudience.onlyPersons,
          isArchived: false,
        ),
        days: [],
      );

      expect(summary.heldCount, 0);
      expect(summary.totalAttendances, 0);
      expect(summary.averageAttendance, 0);
      expect(summary.peakAttendance, 0);
      expect(summary.latestDay, isNull);
    });

    test('sums the rows of the same day into one day', () {
      final summary = MeetingAttendanceSummary(
        meeting: meeting('m1', 'اجتماع'),
        days: [
          makeMeetingDay(d1, persons: 3),
          makeMeetingDay(d1, persons: 1, servants: 1),
          makeMeetingDay(d2, persons: 2, servants: 1),
          makeMeetingDay(d3, persons: 6, servants: 2),
        ],
      );

      expect(summary.heldCount, 3);
      expect(summary.totalAttendances, 16);
      expect(summary.averageAttendance, closeTo(16 / 3, 1e-9));
      expect(summary.peakAttendance, 8);
      expect(summary.latestDay?.day, d3);
      expect(summary.days.map((d) => d.day), [d1, d2, d3]);
      expect(summary.days.first.totalCount, 5);
    });
  });

  group('MeetingsAttendanceAnalysis', () {
    test('merges per-day totals across meetings, sorted ascending', () {
      final analysis = MeetingsAttendanceAnalysis(
        title: 'خدمة',
        meetings: [
          MeetingAttendanceSummary(
            meeting: meeting('m1', 'أول'),
            days: [
              makeMeetingDay(d3, persons: 4),
              makeMeetingDay(d1, persons: 5),
            ],
          ),
          MeetingAttendanceSummary(
            meeting: meeting('m2', 'ثانٍ'),
            days: [
              makeMeetingDay(d2, persons: 3),
              makeMeetingDay(d1, persons: 2),
            ],
          ),
        ],
      );

      final aggregate = analysis.aggregateDays;
      expect(aggregate.map((d) => d.day), [d1, d2, d3]);
      expect(aggregate.map((d) => d.totalCount), [7, 3, 4]);

      expect(analysis.heldCount, 3);
      expect(analysis.totalAttendances, 14);
      expect(analysis.averageAttendance, closeTo(14 / 3, 1e-9));
      expect(analysis.peakAttendance, 7);
      expect(analysis.latestDay?.day, d3);
      expect(analysis.peakDay?.day, d1);
      expect(analysis.hasMeetingBreakdown, isTrue);
    });

    test('merges persons and servants counts separately', () {
      final analysis = MeetingsAttendanceAnalysis(
        title: 'خدمة',
        meetings: [
          MeetingAttendanceSummary(
            meeting: meeting('m1', 'أول'),
            days: [makeMeetingDay(d1, persons: 5, servants: 1)],
          ),
          MeetingAttendanceSummary(
            meeting: meeting('m2', 'ثانٍ'),
            days: [makeMeetingDay(d1, persons: 2, servants: 3)],
          ),
        ],
      );

      final merged = analysis.aggregateDays.single;
      expect(merged.personsCount, 7);
      expect(merged.servantsCount, 4);
      expect(merged.totalCount, 11);
    });

    test('a single meeting has no breakdown', () {
      final analysis = MeetingsAttendanceAnalysis(
        title: 'اجتماع',
        meetings: [
          MeetingAttendanceSummary(
            meeting: meeting('m1', 'اجتماع'),
            days: [makeMeetingDay(d1, persons: 3)],
          ),
        ],
      );

      expect(analysis.hasMeetingBreakdown, isFalse);
      expect(analysis.heldCount, 1);
    });

    test('no meetings yields zeroed metrics', () {
      final analysis = MeetingsAttendanceAnalysis(title: 'فارغ', meetings: []);

      expect(analysis.aggregateDays, isEmpty);
      expect(analysis.heldCount, 0);
      expect(analysis.averageAttendance, 0);
      expect(analysis.peakAttendance, 0);
      expect(analysis.latestDay, isNull);
      expect(analysis.peakDay, isNull);
      expect(analysis.hasMeetingBreakdown, isFalse);
    });
  });
}
