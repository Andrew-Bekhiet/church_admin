import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// The program's `streak`: which items keep the streak alive, and the
/// streak lengths that are celebrated.
class ProgramStreakDef extends Equatable {
  /// Items that count for the streak, by key.
  final List<String> countedItems;

  /// The first milestones, in days.
  final List<int> firstMilestones;

  /// After the last of [firstMilestones], one milestone every this many days;
  /// 0 for none.
  final int milestoneEvery;

  @override
  List<Object?> get props => [countedItems, firstMilestones, milestoneEvery];

  const ProgramStreakDef({
    required this.countedItems,
    required this.firstMilestones,
    required this.milestoneEvery,
  });

  factory ProgramStreakDef.fromJson(Map<String, dynamic> json) {
    final rawCounted = json['counted_items'];
    final rawMilestones = json['milestones'];
    final milestones = rawMilestones is Map<String, dynamic>
        ? rawMilestones
        : const <String, dynamic>{};
    final rawFirst = milestones['first'];

    return ProgramStreakDef(
      countedItems: rawCounted is List
          ? rawCounted.map((key) => key.toString()).toList()
          : const [],
      firstMilestones: rawFirst is List
          ? (rawFirst.whereType<num>().map((days) => days.toInt()).toList()
              ..sort())
          : const [],
      milestoneEvery: (milestones['every'] as num?)?.toInt() ?? 0,
    );
  }

  /// The next streak length to celebrate after [streak] days, or null when
  /// the program celebrates none.
  int? nextMilestoneAfter(int streak) {
    final next = firstMilestones.firstWhereOrNull((days) => days > streak);
    if (next != null) return next;
    if (milestoneEvery <= 0) return null;

    final last = firstMilestones.lastOrNull ?? 0;
    final stepsPast = (streak - last) ~/ milestoneEvery + 1;

    return last + stepsPast * milestoneEvery;
  }
}
