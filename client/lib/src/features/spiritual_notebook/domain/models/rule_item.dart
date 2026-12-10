import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_item.freezed.dart';
part 'rule_item.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(fieldRename: FieldRename.snake)
class RuleItem with _$RuleItem {
  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types. A written rule leaves it to the program.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
    includeToJson: false,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  /// A written rule leaves it to the program.
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool core;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == CoreItemType.check;

  const RuleItem({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
  });

  factory RuleItem.fromJson(Json json) => _$RuleItemFromJson(json);

  /// The item as the Core takes it in a written rule: its key and target.
  Json toWriteJson() => _$RuleItemToJson(this);
}
