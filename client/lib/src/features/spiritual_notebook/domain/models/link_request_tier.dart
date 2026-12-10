import 'package:json_annotation/json_annotation.dart';

/// How well the suggested person matches what was typed.
@JsonEnum(valueField: 'wireName')
enum LinkRequestTier {
  high('high', 'تطابق قوي'),
  medium('medium', 'تطابق متوسط'),

  /// No one suggested.
  weak('weak', 'مفيش تطابق');

  final String wireName;
  final String label;

  const LinkRequestTier(this.wireName, this.label);
}
