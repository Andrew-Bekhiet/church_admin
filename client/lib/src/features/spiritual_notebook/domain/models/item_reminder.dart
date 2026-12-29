import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_reminder.freezed.dart';
part 'item_reminder.g.dart';

@coreModel
@coreFromAndToJson
class ItemReminder with _$ItemReminder {
  @JsonKey(defaultValue: '')
  final String key;

  @JsonKey(defaultValue: false)
  final bool enabled;

  /// His own hour; written even when he has none.
  final String? time;

  /// The program's hour; the Core keeps it, so it is never written.
  @JsonKey(includeToJson: false)
  final String? defaultTime;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? name;

  /// The hour it rings at: his own, or the program's default.
  String? get effectiveTime => time ?? defaultTime;

  const ItemReminder({
    required this.key,
    required this.enabled,
    this.time,
    this.defaultTime,
    this.name,
  });

  factory ItemReminder.fromJson(Json json) => _$ItemReminderFromJson(json);

  ItemReminder named(String? name) => ItemReminder(
    key: key,
    enabled: enabled,
    time: time,
    defaultTime: defaultTime,
    name: name,
  );

  /// The reminder as the Core takes it in `PUT …/item-reminders`.
  Json toWriteJson() => _$ItemReminderToJson(this);
}
