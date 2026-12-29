import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// The span a points board counts.
@coreEnum
enum LeaderboardPeriod {
  /// Since the last Nayrouz.
  year('year'),
  month('month');

  final String wireName;

  const LeaderboardPeriod(this.wireName);
}
