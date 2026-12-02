import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class CohortSummary extends Equatable {
  final String cohortId;
  final String day;
  final List<CohortMemberSummary> items;

  int get linkedCount => items.where((m) => m.linked).length;

  int get markedTodayCount => items.where((m) => m.markedToday).length;

  int get needsEncouragementCount =>
      items.where((m) => m.needsEncouragement).length;

  @override
  List<Object?> get props => [cohortId, day, items];

  const CohortSummary({
    required this.cohortId,
    required this.day,
    required this.items,
  });

  factory CohortSummary.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return CohortSummary(
      cohortId: json['cohort_id']?.toString() ?? '',
      day: json['day']?.toString() ?? '',
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(CohortMemberSummary.fromJson)
                .toList()
          : const [],
    );
  }
}
