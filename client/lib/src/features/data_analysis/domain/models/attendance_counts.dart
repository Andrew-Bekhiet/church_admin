import 'package:church_admin/church_admin.dart';

/// How many of those expected attended, each counted once.
class AttendanceCounts {
  final int attended;
  final int expected;

  double? get rate {
    final isNobodyExpected = expected == 0;

    return isNobodyExpected ? null : attended / expected;
  }

  String get rateLabel => switch (rate) {
    null => '—',
    final rate => '${(rate * 100).toStringAsFixed(0)}%',
  };

  String get label => '$attended من $expected';

  const AttendanceCounts({required this.attended, required this.expected});

  AttendanceCounts.ofDistinctPersons(Iterable<SingleDayRosterMember> members)
    : attended = {
        for (final member in members)
          if (member.attended) member.personId,
      }.length,
      expected = {for (final member in members) member.personId}.length;
}
