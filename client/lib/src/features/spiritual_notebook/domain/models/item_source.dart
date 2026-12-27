import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_source.freezed.dart';
part 'item_source.g.dart';

/// Where one item of a rule or a day comes from (`source`), or where a
/// person's full rule comes from (`full_rule_source`).
@coreModel
@coreFromJson
class ItemSource with _$ItemSource {
  /// A source this version does not know is the program's.
  @JsonKey(
    defaultValue: RuleSource.program,
    unknownEnumValue: RuleSource.program,
  )
  final RuleSource kind;

  /// The class or service whose rule it is, when [kind] is
  /// [RuleSource.cohort].
  final String? cohortId;

  final String? cohortName;

  final String? ruleId;

  final String? setByName;

  const ItemSource({
    required this.kind,
    this.cohortId,
    this.cohortName,
    this.ruleId,
    this.setByName,
  });

  factory ItemSource.fromJson(Json json) => _$ItemSourceFromJson(json);

  CoreCohortKind? cohortKindIn(Iterable<CoreCohort> known) =>
      known.firstWhereOrNull((cohort) => cohort.id == cohortId)?.kind;
}
