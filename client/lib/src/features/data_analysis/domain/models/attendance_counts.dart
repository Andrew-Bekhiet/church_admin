import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';

/// How many of those expected attended, each counted once.
class AttendanceCounts {
  static const int percentScale = 100;

  final int attended;
  final int expected;

  double? get rate {
    final isNobodyExpected = expected == 0;

    return isNobodyExpected ? null : attended / expected;
  }

  String get rateLabel => switch (rate) {
    null => '—',
    final rate => '${(rate * percentScale).toStringAsFixed(0)}%',
  };

  const AttendanceCounts({required this.attended, required this.expected});

  AttendanceCounts.ofDistinctPersons(Iterable<SingleDayRosterMember> members)
    : attended = {
        for (final member in members)
          if (member.attended) member.personId,
      }.length,
      expected = {for (final member in members) member.personId}.length;
}
