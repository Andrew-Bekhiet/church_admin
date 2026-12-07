import 'package:collection/collection.dart';

/// Where a link request came from (church-admin.md §A9).
enum LinkRequestSource {
  /// What the guardian typed.
  join('join', 'بيانات مكتوبة'),

  /// The guardian accepted a sibling suggestion.
  sibling('sibling', 'أخ أو أخت'),

  /// A profile the person wrote from the class link.
  written('written', 'سجّل من لينك الفصل');

  static LinkRequestSource fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? join;

  final String wireName;
  final String label;

  const LinkRequestSource(this.wireName, this.label);
}
