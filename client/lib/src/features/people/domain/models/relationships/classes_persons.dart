import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'classes_persons.g.dart';

@Queryable()
@JsonSerializable()
class ClassesPersons {
  @QueryableField()
  final Person person;
  @QueryableField(graphqlName: 'class')
  final Class class$;
  @QueryableField(label: 'personId')
  final String personId;
  @QueryableField(label: 'classId')
  final String classId;

  const ClassesPersons({
    required this.person,
    required this.class$,
    required this.personId,
    required this.classId,
  });

  factory ClassesPersons.fromJson(Map<String, dynamic> json) =>
      _$ClassesPersonsFromJson(json);
}
