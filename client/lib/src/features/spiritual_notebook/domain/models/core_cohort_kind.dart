import 'package:church_admin/church_admin.dart';

@coreEnum
enum CoreCohortKind {
  service('service', 'خدمة'),
  classCohort('class', 'فصل'),
  group('group', 'مجموعة'),
  servants('servants', 'متابعة الخدام');

  final String wireName;
  final String label;

  const CoreCohortKind(this.wireName, this.label);
}
