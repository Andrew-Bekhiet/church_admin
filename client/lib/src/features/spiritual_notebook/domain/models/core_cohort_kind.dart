import 'package:collection/collection.dart';

enum CoreCohortKind {
  service('service', 'خدمة'),
  classCohort('class', 'فصل'),
  group('group', 'مجموعة'),
  servants('servants', 'متابعة الخدام');

  static CoreCohortKind fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ??
      CoreCohortKind.classCohort;

  final String wireName;
  final String label;

  const CoreCohortKind(this.wireName, this.label);
}
