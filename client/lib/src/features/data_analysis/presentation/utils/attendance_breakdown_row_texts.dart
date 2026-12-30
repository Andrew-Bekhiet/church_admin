import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_row.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/class_attendance_rate_name.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';

extension AttendanceBreakdownRowTexts on AttendanceBreakdownRow {
  String nameIn(Translations texts) => switch (this) {
    ClassAttendanceRow(:final classAttendance) => classAttendance.displayNameIn(
      texts,
    ),
    ServantsAttendanceRow(:final servantsAttendance, :final wholeScope) =>
      servantsAttendance.studyYear?.name ??
          texts.attendance.wholeScopeServants(scope: wholeScope),
  };

  String? countsByGenderIn(Translations texts) => switch (this) {
    ClassAttendanceRow() => null,
    ServantsAttendanceRow(:final servantsAttendance) => [
      if (servantsAttendance.countsOf(Gender.male) case final men
          when men.expected > 0)
        texts.dataAnalysis.breakdown.menServants(
          attended: men.attended,
          expected: men.expected,
        ),
      if (servantsAttendance.countsOf(Gender.female) case final women
          when women.expected > 0)
        texts.dataAnalysis.breakdown.womenServants(
          attended: women.attended,
          expected: women.expected,
        ),
    ].join(' · '),
  };
}
