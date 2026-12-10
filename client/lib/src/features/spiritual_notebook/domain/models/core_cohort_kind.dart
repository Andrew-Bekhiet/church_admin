import 'package:collection/collection.dart';

enum CoreCohortKind {
  service('service', 'خدمة', rulesLabel: 'قانون الخدمة'),
  classCohort('class', 'فصل', rulesLabel: 'قانون الفصل'),
  group('group', 'مجموعة'),
  servants('servants', 'متابعة الخدام', rulesLabel: 'قانون الخدام');

  static CoreCohortKind fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ??
      CoreCohortKind.classCohort;

  final String wireName;
  final String label;

  /// The button that opens the cohort's own rules; none on a group, which
  /// has no rule of its own.
  final String? rulesLabel;

  const CoreCohortKind(this.wireName, this.label, {this.rulesLabel});
}
