import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

@coreEnum
enum TreeThirstState {
  none('none', 'لسه مفيش شجرة'),
  watered('watered', 'مروية'),
  thirsty('thirsty', 'عطشانة'),
  wilting('wilting', 'بتذبل'),
  lastDay('last_day', 'النهارده آخر يوم لشجرته'),
  dead('dead', 'ماتت');

  static TreeThirstState fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? TreeThirstState.none;

  final String wireName;
  final String arabicLabel;

  bool get needsAttention =>
      this == thirsty || this == wilting || this == lastDay || this == dead;

  const TreeThirstState(this.wireName, this.arabicLabel);
}
