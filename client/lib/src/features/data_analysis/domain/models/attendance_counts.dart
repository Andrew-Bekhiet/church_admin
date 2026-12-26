import 'package:church_admin/church_admin.dart';

/// How many of those expected attended, each counted once.
class AttendanceCounts {
  final int attended;
  final int expected;

  String get label => '$attended من $expected';

  String get rateLabel => ClassAttendanceRate.formatRate(
    expected == 0 ? null : attended / expected,
  );

  const AttendanceCounts({required this.attended, required this.expected});

  AttendanceCounts.ofDistinctPersons(Iterable<SingleDayRosterMember> members)
    : attended = {
        for (final member in members)
          if (member.attended) member.personId,
      }.length,
      expected = {for (final member in members) member.personId}.length;
}
