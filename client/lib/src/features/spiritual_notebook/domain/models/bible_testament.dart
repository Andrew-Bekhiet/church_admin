import 'package:church_admin/church_admin.dart';

@coreEnum
enum BibleTestament {
  oldTestament('old', 'العهد القديم'),
  newTestament('new', 'العهد الجديد');

  final String wireName;
  final String label;

  const BibleTestament(this.wireName, this.label);
}
