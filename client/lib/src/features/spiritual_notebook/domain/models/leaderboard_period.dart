import 'package:json_annotation/json_annotation.dart';

/// The span a points board counts.
@JsonEnum(valueField: 'wireName')
enum LeaderboardPeriod {
  /// Since the last Nayrouz.
  year('year', 'السنة (من النيروز)'),
  month('month', 'الشهر ده');

  final String wireName;
  final String label;

  const LeaderboardPeriod(this.wireName, this.label);
}
