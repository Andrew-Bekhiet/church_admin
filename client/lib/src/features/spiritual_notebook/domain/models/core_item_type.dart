import 'package:json_annotation/json_annotation.dart';

/// How a notebook item is marked (`type` of a day, rule or program item).
@JsonEnum(valueField: 'wireName')
enum CoreItemType {
  /// Done or not done.
  check('check'),

  /// Counts up to the item's target.
  count('count');

  final String wireName;

  const CoreItemType(this.wireName);
}
