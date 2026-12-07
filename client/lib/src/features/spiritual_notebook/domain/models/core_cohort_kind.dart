import 'package:collection/collection.dart';

enum CoreCohortKind {
  service('service'),
  classCohort('class'),
  group('group'),
  servants('servants');

  static CoreCohortKind fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ??
      CoreCohortKind.classCohort;

  final String wireName;

  const CoreCohortKind(this.wireName);
}
