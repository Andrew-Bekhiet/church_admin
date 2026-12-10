import 'package:json_annotation/json_annotation.dart';

/// What a medal rewards (medal_def's `category`), in the order «أوسمتي»
/// lists them.
@JsonEnum(valueField: 'wireName')
enum MedalCategory {
  streak('streak', 'الثبات'),
  completeDays('complete_days', 'الأيام الكاملة'),
  tree('tree', 'الشجرة'),
  fruits('fruits', 'الثمر'),
  level('level', 'المستوى'),

  /// A category the Core added after this app: its medals still show.
  other('', 'أوسمة تانية');

  final String wireName;
  final String label;

  const MedalCategory(this.wireName, this.label);
}
