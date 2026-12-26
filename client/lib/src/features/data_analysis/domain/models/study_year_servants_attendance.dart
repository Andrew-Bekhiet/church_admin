import 'package:church_admin/church_admin.dart';

/// The servants of one served study year on a single day.
class StudyYearServantsAttendance {
  static const Map<Gender, String> _genderTitles = {
    Gender.male: 'خدام',
    Gender.female: 'خادمات',
  };

  /// Null for the servants of the whole service, or of a group.
  final StudyYear? studyYear;

  /// Holds each servant once.
  final List<SingleDayRosterMember> servants;

  int get attendedCount => servants.where((s) => s.attended).length;

  int get rosterCount => servants.length;

  String get countsByGenderLabel => [
    for (final MapEntry(key: gender, value: title) in _genderTitles.entries)
      if (servants.where((servant) => servant.gender == gender)
          case final servantsOfGender when servantsOfGender.isNotEmpty)
        '$title ${AttendanceCounts.ofDistinctPersons(servantsOfGender).label}',
  ].join(' · ');

  const StudyYearServantsAttendance({
    required this.studyYear,
    required this.servants,
  });
}
