import 'package:json_annotation/json_annotation.dart';

@JsonEnum(valueField: 'wireName')
enum CoreCohortKind {
  service('service'),
  classCohort('class'),
  group('group'),
  servants('servants');

  final String wireName;

  const CoreCohortKind(this.wireName);
}
