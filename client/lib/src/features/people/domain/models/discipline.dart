import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'discipline.freezed.dart';
part 'discipline.g.dart';

@freezed
@JsonSerializable()
@Queryable()
class Discipline extends ViewableWithID
    with _$Discipline
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;
  @override
  @JsonKey(defaultValue: '')
  @QueryableField()
  final String name;

  @QueryableField()
  final Qualification? qualification;

  @QueryableField()
  final College? college;

  @override
  String? get distinguishingDetail => switch ((qualification, college)) {
    (final qualification?, final college?) =>
      t.people.disciplineDetail.qualificationAndCollege(
        qualification: qualification.name,
        college: college.name,
      ),
    (final qualification?, null) => qualification.name,
    (null, final college?) => college.name,
    (null, null) => null,
  };

  @override
  String get typeName => AdvancedQueriesMetadata().discipline.name;

  const Discipline({
    required this.id,
    required this.name,
    this.qualification,
    this.college,
  });

  factory Discipline.fromJson(Map<String, Object?> json) =>
      _$DisciplineFromJson(json);

  @override
  Json toJson() => _$DisciplineToJson(this);
}
