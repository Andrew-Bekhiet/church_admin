import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/tag.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'persons_tags.g.dart';

@Queryable()
@JsonSerializable()
class PersonsTags {
  @QueryableField()
  final Person person;
  @QueryableField()
  final Tag tag;
  @QueryableField(label: 'personId')
  final String personId;
  @QueryableField(label: 'tagId')
  final String tagId;

  const PersonsTags({
    required this.person,
    required this.tag,
    required this.personId,
    required this.tagId,
  });

  factory PersonsTags.fromJson(Map<String, dynamic> json) =>
      _$PersonsTagsFromJson(json);
}
