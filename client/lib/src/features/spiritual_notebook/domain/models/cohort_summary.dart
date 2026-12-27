import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cohort_summary.freezed.dart';
part 'cohort_summary.g.dart';

@coreModel
@coreFromJson
class CohortSummary with _$CohortSummary {
  @JsonKey(defaultValue: '')
  final String cohortId;

  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <CohortMemberSummary>[])
  final List<CohortMemberSummary> items;

  int get linkedCount => items.where((m) => m.linked).length;

  int get completedTodayCount => items.where((m) => m.completedToday).length;

  int get needsEncouragementCount =>
      items.where((m) => m.needsEncouragement).length;

  int get thirstyCount => items.where((m) => m.isThirsty).length;

  const CohortSummary({
    required this.cohortId,
    required this.day,
    required this.items,
  });

  factory CohortSummary.fromJson(Json json) => _$CohortSummaryFromJson(json);

  /// How long [member]'s tree has been thirsty on this summary's [day], in
  /// words; null while watered or when either is unknown.
  String? thirstyForOf(CohortMemberSummary member) =>
      switch ((member.tree, CairoDay.tryParseWire(day))) {
        (final tree?, final today?) => tree.thirstyForOn(today),
        _ => null,
      };
}
