import 'package:json_annotation/json_annotation.dart';

/// Whose number in Church Admin the typed phone is.
@JsonEnum(valueField: 'wireName')
enum PhoneMatch {
  self('self', 'رقمه هو'),
  father('father', 'رقم الأب'),
  mother('mother', 'رقم الأم');

  final String wireName;
  final String label;

  const PhoneMatch(this.wireName, this.label);
}
