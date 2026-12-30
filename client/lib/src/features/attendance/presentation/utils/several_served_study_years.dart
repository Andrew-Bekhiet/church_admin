import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:collection/collection.dart';

extension SeveralServedStudyYears on MeetingRosterEntry {
  String? severalServedStudyYearsIn(
    Translations texts, {
    required StudyYear? listedUnder,
  }) {
    if (!servesSeveralStudyYears) return null;

    final servedTexts = texts.attendance.servedStudyYears;
    final others = servedStudyYears.whereNot((year) => year == listedUnder);
    if (others.length == 1) return servedTexts.alsoIn(name: others.single.name);

    return servedTexts.count(count: servedStudyYears.length);
  }
}
