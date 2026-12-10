import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_reminder.freezed.dart';
part 'item_reminder.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(fieldRename: FieldRename.snake)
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

  /// The hour it rings at: his own, or the program's default.
  String? get effectiveTime => time ?? defaultTime;

  const ItemReminder({
    required this.key,
    required this.enabled,
    this.time,
    this.defaultTime,
  });

  factory ItemReminder.fromJson(Json json) => _$ItemReminderFromJson(json);

  /// The reminder as the Core takes it in `PUT …/item-reminders`.
  Json toWriteJson() => _$ItemReminderToJson(this);
}
