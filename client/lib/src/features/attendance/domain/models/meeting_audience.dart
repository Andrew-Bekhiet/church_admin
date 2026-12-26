import 'package:church_admin/church_admin.dart';
import 'package:json_annotation/json_annotation.dart';

@JsonEnum()
enum MeetingAudience implements LabeledEnum {
  onlyPersons('المخدومين فقط'),
  onlyServants('الخدام فقط'),
  personsAndServants('المخدومين والخدام');

  @override
  final String label;

  bool get includesPersons =>
      this == MeetingAudience.onlyPersons ||
      this == MeetingAudience.personsAndServants;

  bool get includesServants =>
      this == MeetingAudience.onlyServants ||
      this == MeetingAudience.personsAndServants;

  const MeetingAudience(this.label);
}
