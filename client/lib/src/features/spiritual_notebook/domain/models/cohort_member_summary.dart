import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class CohortMemberSummary extends Equatable {
  /// How many days `days_7d` holds: the last seven, today last.
  static const int lastDaysCount = 7;

  final String personRef;
  final bool linked;
  final bool markedToday;
  final int completeDaysLast7;
  final int streak;
  final int level;
  final int part;
  final bool needsEncouragement;
  final TreeThirstState treeThirstState;
  final String? lastCommunion;

  /// Whether each of the last seven Cairo days was complete, oldest first;
  /// empty from a Core older than `days_7d`.
  final List<bool> lastDays;

  /// Null from a Core older than `tree`.
  final CohortMemberTree? tree;

  /// The name a `core:` member wrote when he joined from a class link; null
  /// for everyone Church Admin knows.
  final String? displayName;

  bool get isCoreOnlyPerson =>
      personRef.startsWith(ResolvedPersonInfo.corePersonPrefix);

  /// A linked member whose tree needs water.
  bool get isThirsty => linked && treeThirstState.needsAttention;

  /// Whether today is complete; from a Core older than `days_7d`, whether he
  /// marked anything today.
  bool get completedToday => lastDays.lastOrNull ?? markedToday;

  @override
  List<Object?> get props => [
    personRef,
    linked,
    markedToday,
    completeDaysLast7,
    streak,
    level,
    part,
    needsEncouragement,
    treeThirstState,
    lastCommunion,
    lastDays,
    tree,
    displayName,
  ];

  const CohortMemberSummary({
    required this.personRef,
    required this.linked,
    required this.markedToday,
    required this.completeDaysLast7,
    required this.streak,
    required this.level,
    required this.part,
    required this.needsEncouragement,
    required this.treeThirstState,
    this.lastDays = const [],
    this.lastCommunion,
    this.tree,
    this.displayName,
  });

  factory CohortMemberSummary.fromJson(Map<String, dynamic> json) =>
      CohortMemberSummary(
        personRef: json['person_ref']?.toString() ?? '',
        linked: json['linked'] == true,
        markedToday: json['marked_today'] == true,
        completeDaysLast7: (json['complete_days_7d'] as num?)?.toInt() ?? 0,
        streak: (json['streak'] as num?)?.toInt() ?? 0,
        level: (json['level'] as num?)?.toInt() ?? 1,
        part: (json['part'] as num?)?.toInt() ?? 1,
        needsEncouragement: json['needs_encouragement'] == true,
        treeThirstState: TreeThirstState.fromWire(
          json['tree_thirst_state']?.toString(),
        ),
        lastCommunion: json['last_communion']?.toString(),
        lastDays: switch (json['days_7d']) {
          final List<dynamic> days when days.length == lastDaysCount => [
            for (final day in days) day == true,
          ],
          _ => const [],
        },
        tree: CohortMemberTree.tryFromJson(json['tree']),
        displayName: switch (json['display_name']) {
          final String name when name.trim().isNotEmpty => name.trim(),
          _ => null,
        },
      );
}
