import 'package:collection/collection.dart';

enum BibleTestament {
  oldTestament('old', 'العهد القديم'),
  newTestament('new', 'العهد الجديد');

  static BibleTestament fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? oldTestament;

  final String wireName;
  final String label;

  const BibleTestament(this.wireName, this.label);
}
