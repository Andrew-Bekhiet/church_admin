import 'package:church_admin/church_admin.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'discipline.freezed.dart';
part 'discipline.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'التخصصات')
class Discipline extends ViewableWithID
    with _$Discipline
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;
  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @QueryableField(label: 'المؤهل')
  final Qualification? qualification;

  @QueryableField(label: 'الكلية')
  final College? college;

  @override
  String? get distinguishingDetail => switch ((qualification, college)) {
    (final qualification?, final college?) =>
      '${qualification.name}، ${college.name}',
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
