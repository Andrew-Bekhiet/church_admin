import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum BibleTestament {
  oldTestament('old'),
  newTestament('new');

  final String wireName;

  const BibleTestament(this.wireName);
}
