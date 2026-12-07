import 'package:collection/collection.dart';

/// How well the suggested person matches what was typed (church-admin.md §A9).
enum LinkRequestTier {
  high('high', 'تطابق قوي'),
  medium('medium', 'تطابق متوسط'),

  /// No one suggested.
  weak('weak', 'مفيش تطابق');

  static LinkRequestTier fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? weak;

  final String wireName;
  final String label;

  const LinkRequestTier(this.wireName, this.label);
}
