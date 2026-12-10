import 'package:json_annotation/json_annotation.dart';

/// Where a link request came from.
@JsonEnum(valueField: 'wireName')
enum LinkRequestSource {
  /// What the guardian typed.
  join('join', 'بيانات مكتوبة'),

  /// The guardian accepted a sibling suggestion.
  sibling('sibling', 'أخ أو أخت'),

  /// A profile the person wrote from the class link.
  written('written', 'سجّل من لينك الفصل');

  final String wireName;
  final String label;

  const LinkRequestSource(this.wireName, this.label);
}
