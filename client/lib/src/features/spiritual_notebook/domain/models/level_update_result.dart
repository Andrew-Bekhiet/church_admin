import 'package:equatable/equatable.dart';

class LevelUpdateResult extends Equatable {
  final int level;
  final int part;
  final String levelSince;
  final int completeDays;
  final int daysNeeded;

  @override
  List<Object?> get props => [
    level,
    part,
    levelSince,
    completeDays,
    daysNeeded,
  ];

  const LevelUpdateResult({
    required this.level,
    required this.part,
    required this.levelSince,
    required this.completeDays,
    required this.daysNeeded,
  });

  factory LevelUpdateResult.fromJson(Map<String, dynamic> json) =>
      LevelUpdateResult(
        level: (json['level'] as num?)?.toInt() ?? 1,
        part: (json['part'] as num?)?.toInt() ?? 1,
        levelSince: json['level_since']?.toString() ?? '',
        completeDays: (json['complete_days'] as num?)?.toInt() ?? 0,
        daysNeeded: (json['days_needed'] as num?)?.toInt() ?? 120,
      );
}
