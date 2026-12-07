import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_item.freezed.dart';
part 'rule_item.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class RuleItem with _$RuleItem {
  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  @JsonKey(defaultValue: false)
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

  Map<String, dynamic> toWriteJson() => {
    'key': key,
    'target': target,
  };
}
