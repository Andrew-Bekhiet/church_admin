import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ProgressSnapshot extends Equatable {
  final int streak;
  final int longestStreak;
  final int level;
  final int part;
  final int completeDays;
  final int daysNeeded;
  final int? streakMilestone;
  final TreeSnapshot tree;

  @override
  List<Object?> get props => [
    streak,
    longestStreak,
    level,
    part,
    completeDays,
    daysNeeded,
    streakMilestone,
    tree,
  ];

  const ProgressSnapshot({
    required this.streak,
    required this.longestStreak,
    required this.level,
    required this.part,
    required this.completeDays,
    required this.daysNeeded,
    required this.tree,
    this.streakMilestone,
  });

  factory ProgressSnapshot.fromJson(Map<String, dynamic> json) {
    final rawTree = json['tree'];

    return ProgressSnapshot(
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      part: (json['part'] as num?)?.toInt() ?? 1,
      completeDays: (json['complete_days'] as num?)?.toInt() ?? 0,
      daysNeeded: (json['days_needed'] as num?)?.toInt() ?? 120,
      streakMilestone: (json['streak_milestone'] as num?)?.toInt(),
      tree: rawTree is Map<String, dynamic>
          ? TreeSnapshot.fromJson(rawTree)
          : const TreeSnapshot(
              stage: 0,
              daysOnTree: 0,
              thirst: TreeThirst(level: 0, state: TreeThirstState.none),
              thirsty: false,
              dead: false,
            ),
    );
  }
}
