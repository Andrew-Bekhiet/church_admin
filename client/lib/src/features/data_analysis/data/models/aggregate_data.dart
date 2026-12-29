import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'aggregate_data.freezed.dart';
part 'aggregate_data.g.dart';

@freezed
@JsonSerializable()
@Queryable()
class AggregateData with _$AggregateData {
  @QueryableField()
  final int? count;
  @JsonKey(readValue: _readLastRecordedByInfo)
  @QueryableField()
  final LastRecordedByInfo? max;
  @JsonKey(readValue: _readLastRecordedByInfo)
  @QueryableField()
  final LastRecordedByInfo? min;

  const AggregateData({
    this.count,
    this.max,
    this.min,
  });
  factory AggregateData.fromJson(Map<String, Object?> json) =>
      _$AggregateDataFromJson(json);

  Map<String, dynamic> toJson() => _$AggregateDataToJson(this);
}

Map<Object?, Object?>? _readLastRecordedByInfo(
  Map<Object?, Object?> json,
  String field,
) {
  final info = json[field] as Map<Object?, Object?>?;

  return info?['time'] == null ? null : info;
}
