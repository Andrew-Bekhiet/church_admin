import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class CohortMemberSummary extends Equatable {
  static const String corePersonPrefix = 'core:';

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

  bool get isCoreOnlyPerson => personRef.startsWith(corePersonPrefix);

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
    this.lastCommunion,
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
      );
}
