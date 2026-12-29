import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_cohort.freezed.dart';
part 'core_cohort.g.dart';

@coreModel
@coreFromJson
class CoreCohort with _$CoreCohort {
  /// What the sync puts before a class's, a service's and a group's id in
  /// its cohort's [ref].
  static const String classRefPrefix = 'cls:';
  static const String serviceRefPrefix = 'svc:';
  static const String groupRefPrefix = 'grp:';

  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: '')
  final String ref;

  @JsonKey(defaultValue: '')
  final String name;

  @JsonKey(
    defaultValue: CoreCohortKind.classCohort,
    unknownEnumValue: CoreCohortKind.classCohort,
  )
  final CoreCohortKind kind;

  final String? parentRef;

  final int? studyYear;

  @JsonKey(defaultValue: false)
  final bool deleted;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? updatedAt;

  /// Whether the caller may set a rule for the whole cohort.
  @JsonKey(defaultValue: false)
  final bool canSetRule;

  /// Whether the caller may set a rule for a service's servants; only a
  /// service says so.
  @JsonKey(defaultValue: false)
  final bool canSetServantsRule;

  bool get isServantsCohort => kind == CoreCohortKind.servants;

  GroupAudience get ownAudience =>
      isServantsCohort ? GroupAudience.servants : GroupAudience.members;

  /// Whether the caller may add a rule for the whole cohort: on a servants
  /// cohort that is the servants' rule, the priest's alone.
  bool get canSetGroupRule =>
      isServantsCohort ? canSetServantsRule : canSetRule;

  const CoreCohort({
    required this.id,
    required this.ref,
    required this.name,
    required this.kind,
    required this.deleted,
    this.canSetRule = false,
    this.canSetServantsRule = false,
    this.parentRef,
    this.studyYear,
    this.updatedAt,
  });

  factory CoreCohort.fromJson(Json json) => _$CoreCohortFromJson(json);
}
