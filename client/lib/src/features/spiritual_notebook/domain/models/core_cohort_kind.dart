import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum CoreCohortKind {
  service('service', 'خدمة', rulesLabel: 'قانون الخدمة'),
  classCohort('class', 'فصل', rulesLabel: 'قانون الفصل'),
  group('group', 'مجموعة'),
  servants('servants', 'متابعة الخدام', rulesLabel: 'قانون الخدام');

  final String wireName;
  final String label;

  /// The button that opens the cohort's own rules; none on a group, which
  /// has no rule of its own.
  final String? rulesLabel;

  const CoreCohortKind(this.wireName, this.label, {this.rulesLabel});

  /// [name] after [label], unless it starts with it.
  String named(String name) => name.startsWith(label) ? name : '$label $name';
}
