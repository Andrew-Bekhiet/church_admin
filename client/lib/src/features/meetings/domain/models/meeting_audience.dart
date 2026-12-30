import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:json_annotation/json_annotation.dart';

@JsonEnum()
enum MeetingAudience implements LabeledEnum {
  onlyPersons,
  onlyServants,
  personsAndServants;

  @override
  String get label => t.meetings.audience(audience: this);

  bool get includesPersons =>
      this == MeetingAudience.onlyPersons ||
      this == MeetingAudience.personsAndServants;

  bool get includesServants =>
      this == MeetingAudience.onlyServants ||
      this == MeetingAudience.personsAndServants;
}
