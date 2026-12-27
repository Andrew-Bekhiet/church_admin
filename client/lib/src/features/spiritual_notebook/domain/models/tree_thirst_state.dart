import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum TreeThirstState {
  none('none', 'لسه مفيش شجرة'),
  watered('watered', 'مروية'),
  thirsty('thirsty', 'عطشانة'),
  wilting('wilting', 'بتذبل'),
  lastDay('last_day', 'النهارده آخر يوم لشجرته'),
  dead('dead', 'ماتت');

  final String wireName;
  final String arabicLabel;

  bool get needsAttention =>
      this == thirsty || this == wilting || this == lastDay || this == dead;

  const TreeThirstState(this.wireName, this.arabicLabel);
}
