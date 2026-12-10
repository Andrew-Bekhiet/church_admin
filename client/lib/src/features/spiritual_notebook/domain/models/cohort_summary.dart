import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class CohortSummary extends Equatable {
  final String cohortId;
  final String day;
  final List<CohortMemberSummary> items;

  int get linkedCount => items.where((m) => m.linked).length;

  int get completedTodayCount => items.where((m) => m.completedToday).length;

  int get needsEncouragementCount =>
      items.where((m) => m.needsEncouragement).length;

  int get thirstyCount => items.where((m) => m.isThirsty).length;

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

  /// How long [member]'s tree has been thirsty on this summary's [day], in
  /// words; null while watered or when either is unknown.
  String? thirstyForOf(CohortMemberSummary member) =>
      switch ((member.tree, CairoDay.tryParseWire(day))) {
        (final tree?, final today?) => tree.thirstyForOn(today),
        _ => null,
      };
}
