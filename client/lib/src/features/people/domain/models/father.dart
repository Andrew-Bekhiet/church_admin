import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'father.freezed.dart';
part 'father.g.dart';

@freezed
@JsonSerializable()
@Queryable()
class Father extends ViewableWithID with _$Father implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField()
  final String name;

  final String? churchId;

  @QueryableField(label: 'isHidden')
  final bool isHidden;

  @override
  String get typeName => AdvancedQueriesMetadata().father.name;

  const Father({
    required this.id,
    required this.name,
    this.isHidden = true,
    this.churchId,
  });

  factory Father.fromJson(Map<String, Object?> json) => _$FatherFromJson(json);

  @override
  Json toJson() => _$FatherToJson(this);
}
