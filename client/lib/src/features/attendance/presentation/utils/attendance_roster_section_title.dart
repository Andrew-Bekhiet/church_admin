import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_section.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';

extension AttendanceRosterSectionTitle on AttendanceRosterSection {
  String titleIn(Translations texts, {required WholeScope wholeScope}) {
    if (studyYear case final studyYear?) return studyYear.name;

    return ofServants
        ? texts.attendance.wholeScopeServants(scope: wholeScope)
        : texts.attendance.groupedRoster.noStudyYear;
  }
}
