import 'package:collection/collection.dart';

/// Whose number in Church Admin the typed phone is (church-admin.md §A9).
enum PhoneMatch {
  self('self', 'رقمه هو'),
  father('father', 'رقم الأب'),
  mother('mother', 'رقم الأم');

  /// Null when the typed phone matches no one.
  static PhoneMatch? fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw);

  final String wireName;
  final String label;

  const PhoneMatch(this.wireName, this.label);
}
