import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum CoreCohortKind {
  service('service'),
  classCohort('class'),
  group('group'),
  servants('servants');

  final String wireName;

  const CoreCohortKind(this.wireName);
}
