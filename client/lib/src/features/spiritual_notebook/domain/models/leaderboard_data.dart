import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class LeaderboardData extends Equatable {
  final int? studyYear;
  final LeaderboardPeriod period;
  final String? from;
  final String? to;
  final List<int> studyYears;
  final LeaderboardRules? rules;
  final List<LeaderboardEntry> items;

  @override
  List<Object?> get props => [
    studyYear,
    period,
    from,
    to,
    studyYears,
    rules,
    items,
  ];

  const LeaderboardData({
    required this.period,
    required this.studyYears,
    required this.items,
    this.studyYear,
    this.from,
    this.to,
    this.rules,
  });

  factory LeaderboardData.fromJson(Map<String, dynamic> json) {
    final rawYears = json['study_years'];
    final rawRules = json['rules'];
    final rawItems = json['items'];

    return LeaderboardData(
      studyYear: (json['study_year'] as num?)?.toInt(),
      period: LeaderboardPeriod.fromWire(json['period']?.toString()),
      from: json['from']?.toString(),
      to: json['to']?.toString(),
      studyYears: rawYears is List
          ? rawYears.whereType<num>().map((n) => n.toInt()).toList()
          : const [],
      rules: rawRules is Map<String, dynamic>
          ? LeaderboardRules.fromJson(rawRules)
          : null,
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(LeaderboardEntry.fromJson)
                .toList()
          : const [],
    );
  }
}
