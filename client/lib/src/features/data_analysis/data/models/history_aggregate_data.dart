import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/data_analysis/data/models/aggregate_data.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_aggregate_data.freezed.dart';
part 'history_aggregate_data.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'HistoryAggregateData')
class HistoryAggregateData with _$HistoryAggregateData {
  @QueryableField(label: 'aggregate')
  final AggregateData aggregate;
  final List<LastRecordedByInfo> nodes;

  const HistoryAggregateData({
    required this.aggregate,
    this.nodes = const [],
  });

  factory HistoryAggregateData.fromJson(Json json) =>
      _$HistoryAggregateDataFromJson(json);

  Json toJson() => _$HistoryAggregateDataToJson(this);
}

extension LatestHistoryRecord on HistoryAggregateData? {
  LastRecordedByInfo? latestOr(List<LastRecordedByInfo>? history) =>
      this?.aggregate.max ?? history?.singleOrNull;
}
