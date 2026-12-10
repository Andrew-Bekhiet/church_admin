import 'package:json_annotation/json_annotation.dart';

@JsonEnum(valueField: 'wireName')
enum CoreCohortKind {
  service('service', 'خدمة'),
  classCohort('class', 'فصل'),
  group('group', 'مجموعة'),
  servants('servants', 'متابعة الخدام');

  final String wireName;
  final String label;

  const CoreCohortKind(this.wireName, this.label);
}
