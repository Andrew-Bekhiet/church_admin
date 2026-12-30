import 'dart:collection';

import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_row.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/class_attendance_rate.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/study_year_servants_attendance.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:collection/collection.dart';

/// A [MeetingsAttendanceAnalysis] scoped to a single day, where averages and
/// trends are meaningless. It instead joins the day's attendance against the
/// roster to expose attendance rates per class (study year + gender).
///
/// Counting is person-grained: a person who attends two meetings, or as both
/// servant and member, is a single attendee — so every rate stays `<= 100%`.
/// Classes hold their members only; servants are counted by the study years
/// they serve.
class SingleDayMeetingsAttendanceAnalysis extends MeetingsAttendanceAnalysis {
  static const int _fewestClassesToRank = 2;

  // Null when [class$] doesn't match the slice at all; otherwise the number
  // of fields the class covers itself rather than through a null wildcard.
  static int? _matchSpecificity(Class class$, int? studyYearId, Gender gender) {
    final studyYearScore = switch ((
      class$.studyYearFromOrder,
      class$.studyYearToOrder,
    )) {
      (null, _) || (_, null) => 0,
      (final from?, final to?)
          when studyYearId != null &&
              from <= studyYearId &&
              studyYearId <= to =>
        1,
      _ => null,
    };
    final genderScore = switch (class$.serviceGender) {
      Gender.any => 0,
      final classGender when classGender == gender => 1,
      _ => null,
    };

    return switch ((studyYearScore, genderScore)) {
      (final year?, final gender?) => year + gender,
      _ => null,
    };
  }

  final List<SingleDayRosterMember> rosterMembers;

  /// Classes of the analysed scope, used to resolve real names and colours for
  /// each slice. Empty when the scope can't be mapped to classes (e.g. groups).
  final List<Class> classes;

  final WholeScope wholeScope;

  late final AttendanceCounts counts = AttendanceCounts.ofDistinctPersons(
    rosterMembers,
  );

  late final List<ClassAttendanceRate> classAttendanceRates =
      _computeClassAttendanceRates();

  late final List<({ClassAttendanceRate attendance, double rate})>
  _ratedClasses = [
    for (final attendance in classAttendanceRates)
      if (attendance.counts.rate case final rate?)
        (attendance: attendance, rate: rate),
  ];

  /// Holds each servant once, however many meetings and study years they serve.
  late final List<SingleDayRosterMember> servants = rosterMembers
      .where((member) => member.asServant)
      .groupListsBy((member) => member.personId)
      .values
      .map(_mergeRowsOfServant)
      .toList();

  late final List<StudyYearServantsAttendance> servantsAttendanceByStudyYear =
      _computeServantsAttendanceByStudyYear();

  /// Empty when the only row would repeat the whole day's counts without
  /// telling men from women.
  late final List<AttendanceBreakdown> breakdowns = _computeBreakdowns();

  bool get hasClassRanking => _ratedClasses.length >= _fewestClassesToRank;

  ClassAttendanceRate? get topClass =>
      maxBy(_ratedClasses, (c) => c.rate)?.attendance;

  ClassAttendanceRate? get lowestClass =>
      _ratedClasses.length < _fewestClassesToRank
      ? null
      : minBy(_ratedClasses, (c) => c.rate)?.attendance;

  SingleDayMeetingsAttendanceAnalysis({
    required this.rosterMembers,
    required this.wholeScope,
    required super.title,
    required super.meetings,
    this.classes = const [],
    super.color,
  });

  List<AttendanceBreakdown> _computeBreakdowns() {
    final breakdowns = [
      if (classAttendanceRates.isNotEmpty)
        AttendanceBreakdown(
          audience: AttendanceRosterAudienceView.persons,
          counts: AttendanceCounts.ofDistinctPersons(
            rosterMembers.whereNot((member) => member.asServant),
          ),
          rows: [
            for (final rate in classAttendanceRates) ClassAttendanceRow(rate),
          ],
        ),
      if (servants.isNotEmpty)
        AttendanceBreakdown(
          audience: AttendanceRosterAudienceView.servants,
          counts: AttendanceCounts.ofDistinctPersons(servants),
          rows: [
            for (final attendance in servantsAttendanceByStudyYear)
              ServantsAttendanceRow(attendance, wholeScope: wholeScope),
          ],
        ),
    ];

    final hasSeveralRows =
        breakdowns.expand((breakdown) => breakdown.rows).length > 1;
    final servantsAreMenAndWomen = servants
        .map((servant) => servant.gender)
        .toSet()
        .containsAll([Gender.male, Gender.female]);

    return hasSeveralRows || servantsAreMenAndWomen ? breakdowns : const [];
  }

  SingleDayRosterMember _mergeRowsOfServant(List<SingleDayRosterMember> rows) {
    final servesWholeScope = rows.any((row) => row.servesWholeScope);

    return SingleDayRosterMember(
      personId: rows.first.personId,
      gender: rows.first.gender,
      attended: rows.any((row) => row.attended),
      asServant: true,
      servedStudyYears: servesWholeScope
          ? const []
          : rows.expand((row) => row.servedStudyYears).toSet().toList(),
    );
  }

  List<StudyYearServantsAttendance> _computeServantsAttendanceByStudyYear() {
    final wholeScope = servants
        .where((servant) => servant.servesWholeScope)
        .toList();
    final servedStudyYears = servants
        .expand((servant) => servant.servedStudyYears)
        .toSet()
        .sortedBy((studyYear) => studyYear.order);

    return [
      if (wholeScope.isNotEmpty)
        StudyYearServantsAttendance(studyYear: null, servants: wholeScope),
      for (final studyYear in servedStudyYears)
        StudyYearServantsAttendance(
          studyYear: studyYear,
          servants: servants
              .where((s) => s.servedStudyYears.contains(studyYear))
              .toList(),
        ),
    ];
  }

  List<ClassAttendanceRate> _computeClassAttendanceRates() {
    final personKey = <String, (int?, Gender)>{};
    final personAttended = <String, bool>{};
    final names = <(int?, Gender), String?>{};

    for (final member in rosterMembers.whereNot((m) => m.asServant)) {
      final key = (member.studyYearId, member.gender);
      personKey.putIfAbsent(member.personId, () => key);
      personAttended.update(
        member.personId,
        (attended) => attended || member.attended,
        ifAbsent: () => member.attended,
      );
      names.putIfAbsent(key, () => member.studyYearName);
    }

    final rosterCounts = <(int?, Gender), int>{};
    final attendedCounts = <(int?, Gender), int>{};

    for (final MapEntry(key: personId, value: key) in personKey.entries) {
      rosterCounts.update(key, (count) => count + 1, ifAbsent: () => 1);
      if (personAttended[personId] ?? false) {
        attendedCounts.update(key, (count) => count + 1, ifAbsent: () => 1);
      }
    }

    final byKey = SplayTreeMap<(int?, Gender), List<ClassAttendanceRate>>(
      _compareStudyYearGenderKeys,
    );

    for (final MapEntry(:key, value: rosterCount) in rosterCounts.entries) {
      final matched = _matchClasses(key.$1, key.$2);

      byKey[key] = [
        for (final class$ in matched.isEmpty ? const <Class?>[null] : matched)
          ClassAttendanceRate(
            studyYearId: key.$1,
            studyYearName: names[key],
            gender: key.$2,
            counts: AttendanceCounts(
              attended: attendedCounts[key] ?? 0,
              expected: rosterCount,
            ),
            className: class$?.name,
            classColor: class$?.color,
          ),
      ];
    }

    return byKey.values.flattened.toList();
  }

  int _compareStudyYearGenderKeys((int?, Gender) a, (int?, Gender) b) {
    final studyYearCompare = (a.$1 ?? -1).compareTo(b.$1 ?? -1);
    if (studyYearCompare != 0) return studyYearCompare;

    return a.$2.index.compareTo(b.$2.index);
  }

  // Every class matching the slice most specifically, narrowest study year
  // range first. Covering the study year or gender beats a null wildcard, so
  // a service-wide "general" class can't steal slices from graded classes,
  // while a single-year class and a range class covering the same year both
  // keep it.
  List<Class> _matchClasses(int? studyYearId, Gender gender) {
    final candidates = [
      for (final class$ in classes)
        if (_matchSpecificity(class$, studyYearId, gender)
            case final specificity?)
          (class$, specificity),
    ];
    final bestSpecificity = candidates
        .map((candidate) => candidate.$2)
        .maxOrNull;
    int studyYearSpan(Class class$) =>
        (class$.studyYearToOrder ?? 0) - (class$.studyYearFromOrder ?? 0);

    return [
      for (final (class$, specificity) in candidates)
        if (specificity == bestSpecificity) class$,
    ].sorted(
      (a, b) => switch (studyYearSpan(a).compareTo(studyYearSpan(b))) {
        0 => a.name.compareTo(b.name),
        final bySpan => bySpan,
      },
    );
  }
}
