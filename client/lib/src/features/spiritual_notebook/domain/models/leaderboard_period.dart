import 'package:collection/collection.dart';

/// The span a points board counts (church-admin.md §A12).
enum LeaderboardPeriod {
  /// Since the last Nayrouz.
  year('year', 'السنة (من النيروز)'),
  month('month', 'الشهر ده');

  static LeaderboardPeriod fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? year;

  final String wireName;
  final String label;

  const LeaderboardPeriod(this.wireName, this.label);
}
