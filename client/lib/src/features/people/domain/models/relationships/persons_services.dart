import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'persons_services.g.dart';

@Queryable()
@JsonSerializable()
class PersonsServices {
  @QueryableField()
  final Person person;
  @QueryableField()
  final Service service;
  @QueryableField(label: 'personId')
  final String personId;
  @QueryableField(label: 'serviceId')
  final String serviceId;

  const PersonsServices({
    required this.person,
    required this.service,
    required this.personId,
    required this.serviceId,
  });

  factory PersonsServices.fromJson(Map<String, dynamic> json) =>
      _$PersonsServicesFromJson(json);
}
