import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'college.freezed.dart';
part 'college.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'الكليات')
class College extends ViewableWithID
    with _$College
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;
  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;
  final String? universityId;

  @override
  String get typeName => AdvancedQueriesMetadata().college.name;

  const College({
    required this.id,
    required this.name,
    this.universityId,
  });

  factory College.fromJson(Map<String, Object?> json) =>
      _$CollegeFromJson(json);

  @override
  Json toJson() => _$CollegeToJson(this);
}
