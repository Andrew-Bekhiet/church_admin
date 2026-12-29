import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/utils/enabled_filters.dart';
import 'package:church_admin/src/features/advanced_search/utils/enabled_order_bys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'advanced_query.freezed.dart';
part 'advanced_query.g.dart';

@freezed
@JsonSerializable()
class AdvancedQuery with _$AdvancedQuery implements ToJson, SerializableExtra {
  final String? name;
  @JsonKey(fromJson: queryableTypeFromJson, toJson: queryableTypeToJson)
  final QueryableType queryableType;
  @JsonKey(fromJson: conditionsFromJson, toJson: conditionsToJson)
  final List<Filter> filters;
  final LogicalOperator logicalOperator;
  @JsonKey(fromJson: orderBysFromJson, toJson: orderBysToJson)
  final List<OrderBy> orderBy;
  final int? limit;

  @override
  String get typeName => 'AdvancedQuery';

  const AdvancedQuery({
    required this.queryableType,
    this.filters = const [],
    this.logicalOperator = LogicalOperator.and,
    this.orderBy = const [],
    this.name,
    this.limit,
  });

  factory AdvancedQuery.fromJson(Map<String, Object?> json) =>
      _$AdvancedQueryFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$AdvancedQueryToJson(this);

  AdvancedQuery withEnabledFields() => copyWith(
    filters: filters.whereEnabled(),
    orderBy: orderBy.whereEnabled(),
  );

  Json serializeFilter() =>
      logicalOperator.queryToJson(const DotField(), filters);
}

List<Json> conditionsToJson(List<Filter> data) =>
    data.map((c) => c.toJson()).toList();

List<Filter> conditionsFromJson(List<dynamic> data) =>
    data.map((d) => Filter.fromJson((d as Map).cast())).toList();

List<Json> orderBysToJson(List<OrderBy> data) =>
    data.map((o) => o.toJson()).toList();

List<OrderBy> orderBysFromJson(List<dynamic> data) =>
    data.map((d) => OrderBy.fromJson((d as Map).cast())).toList();

QueryableType queryableTypeFromJson(String data) =>
    AdvancedQueriesMetadata().allQueryables.firstWhere((qt) => qt.name == data);

String queryableTypeToJson(QueryableType data) => data.name;
