import 'package:church_admin/church_admin.dart';

@coreEnum
enum CoreCohortKind {
  service('service'),
  classCohort('class'),
  group('group'),
  servants('servants');

  final String wireName;

  const CoreCohortKind(this.wireName);
}
