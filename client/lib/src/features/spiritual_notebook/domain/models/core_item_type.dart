import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';

/// How a notebook item is marked (`type` of a day, rule or program item).
@JsonEnum(valueField: 'wireName')
enum CoreItemType {
  /// Done or not done.
  check('check'),

  /// Counts up to the item's target.
  count('count');

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types.
  static CoreItemType fromWire(String? raw) => raw == null
      ? CoreItemType.check
      : values.firstWhereOrNull((type) => type.wireName == raw) ??
            CoreItemType.count;

  final String wireName;

  const CoreItemType(this.wireName);
}
