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

part 'church.freezed.dart';
part 'church.g.dart';

@freezed
@JsonSerializable()
@Queryable()
class Church extends ViewableWithID with _$Church implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField()
  final String name;

  @QueryableField(label: 'isHidden')
  final bool isHidden;

  @override
  String get typeName => AdvancedQueriesMetadata().church.name;

  const Church({
    required this.id,
    required this.name,
    this.isHidden = true,
  });

  factory Church.fromJson(Map<String, Object?> json) => _$ChurchFromJson(json);

  @override
  Json toJson() => _$ChurchToJson(this);
}
