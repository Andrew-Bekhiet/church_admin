import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum TreeThirstState {
  none('none'),
  watered('watered'),
  thirsty('thirsty'),
  wilting('wilting'),
  lastDay('last_day'),
  dead('dead');

  final String wireName;

  bool get needsAttention =>
      this == thirsty || this == wilting || this == lastDay || this == dead;

  const TreeThirstState(this.wireName);
}
