import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum BibleTestament {
  oldTestament('old', 'العهد القديم'),
  newTestament('new', 'العهد الجديد');

  final String wireName;
  final String label;

  const BibleTestament(this.wireName, this.label);
}
