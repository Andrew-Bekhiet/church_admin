import 'dart:ui';

import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'tag.freezed.dart';
part 'tag.g.dart';

@freezed
@JsonSerializable()
@Queryable()
class Tag extends ViewableWithID with _$Tag implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;
  @override
  @JsonKey(defaultValue: '')
  @QueryableField()
  final String name;
  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField()
  final Color? color;

  @override
  String get typeName => AdvancedQueriesMetadata().tag.name;

  const Tag({
    required this.id,
    required this.name,
    this.color,
  });

  factory Tag.fromJson(Map<String, Object?> json) => _$TagFromJson(json);

  @override
  Json toJson() => _$TagToJson(this);
}
