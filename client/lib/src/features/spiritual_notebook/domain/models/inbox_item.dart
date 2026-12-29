import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'inbox_item.freezed.dart';
part 'inbox_item.g.dart';

@coreModel
@coreFromJson
class InboxItem with _$InboxItem {
  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: '')
  final String kind;

  @JsonKey(defaultValue: '')
  final String title;

  @JsonKey(defaultValue: '')
  final String body;

  @JsonKey(readValue: CoreJson.object)
  final Map<String, dynamic> data;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? createdAt;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? readAt;

  bool get isRead => readAt != null;

  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.data,
    this.createdAt,
    this.readAt,
  });

  factory InboxItem.fromJson(Json json) => _$InboxItemFromJson(json);
}
