import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_cohort.freezed.dart';
part 'core_cohort.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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

  bool get isServantsCohort => kind == CoreCohortKind.servants;

  const CoreCohort({
    required this.id,
    required this.ref,
    required this.name,
    required this.kind,
    required this.deleted,
    this.parentRef,
    this.studyYear,
    this.updatedAt,
  });

  factory CoreCohort.fromJson(Json json) => _$CoreCohortFromJson(json);
}
