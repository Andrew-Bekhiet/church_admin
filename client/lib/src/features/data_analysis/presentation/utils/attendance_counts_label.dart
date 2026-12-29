import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';

extension AttendanceCountsLabel on AttendanceCounts {
  String labelIn(Translations texts) => texts.dataAnalysis.breakdown.counts(
    attended: attended,
    expected: expected,
  );
}
