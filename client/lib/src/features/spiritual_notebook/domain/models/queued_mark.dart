import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'queued_mark.freezed.dart';
part 'queued_mark.g.dart';

@coreModel
@coreFromAndToJson
class QueuedMark with _$QueuedMark {
  // A kept time that is not a time reads as the epoch.
  static DateTime _timeOrEpoch(Object? raw) =>
      CoreJson.time(raw) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  static String _utcTime(DateTime time) => time.toUtc().toIso8601String();

  @JsonKey(defaultValue: '')
  final String opId;

  @JsonKey(defaultValue: '')
  final String profileId;

  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(defaultValue: '')
  final String item;

  @JsonKey(defaultValue: 0)
  final int value;

  @JsonKey(fromJson: _timeOrEpoch, toJson: _utcTime)
  final DateTime createdAt;

  const QueuedMark({
    required this.opId,
    required this.profileId,
    required this.day,
    required this.item,
    required this.value,
    required this.createdAt,
  });

  factory QueuedMark.fromJson(Json json) => _$QueuedMarkFromJson(json);

  /// Whether [other] sets the same item of the same day: the Core keeps
  /// only the value sent last, so the later of the two replaces the earlier.
  bool isForSameItemAs(QueuedMark other) =>
      profileId == other.profileId && day == other.day && item == other.item;

  Json toJson() => _$QueuedMarkToJson(this);
}
