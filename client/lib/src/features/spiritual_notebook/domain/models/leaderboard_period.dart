import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// The span a points board counts.
@coreEnum
enum LeaderboardPeriod {
  /// Since the last Nayrouz.
  year('year', 'السنة (من النيروز)'),
  month('month', 'الشهر ده');

  final String wireName;
  final String label;

  const LeaderboardPeriod(this.wireName, this.label);
}
