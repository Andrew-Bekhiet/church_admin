import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_item.freezed.dart';
part 'rule_item.g.dart';

@freezed
@coreFromAndToJson
class RuleItem with _$RuleItem {
  /// What a free item's key starts with; the rest is 8 lowercase hex.
  static const String customKeyPrefix = 'c_';

  /// What a reading's key starts with; the rest is 8 lowercase hex.
  static const String readingKeyPrefix = 'r_';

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

  /// A free item's title, which the program does not name.
  @JsonKey(includeToJson: false)
  final String? title;

  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ReadingSpec? reading;

  /// Who put the item in the rule; none from a Core that does not say.
  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ItemSource? source;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == CoreItemType.check;

  const RuleItem({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
    this.title,
    this.reading,
    this.source,
  });

  factory RuleItem.fromJson(Json json) => _$RuleItemFromJson(json);

  /// The entry of a weekday the Core takes: a free item carries its title
  /// and type, a reading its range, as the Core keeps them only in the rule.
  Json toWriteJson() => {
    ..._$RuleItemToJson(this),
    if (title case final title? when key.startsWith(customKeyPrefix))
      'custom': {'title': title, 'type': type.wireName},
    if (reading case final reading? when key.startsWith(readingKeyPrefix))
      'reading': reading.toWriteJson(),
  };
}
