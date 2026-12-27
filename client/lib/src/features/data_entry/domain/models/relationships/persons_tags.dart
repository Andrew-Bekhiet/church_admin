import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'persons_tags.g.dart';

@Queryable(label: 'شارات المخدوم')
@JsonSerializable()
class PersonsTags {
  @QueryableField(label: 'بيانات المخدوم')
  final Person person;
  @QueryableField(label: 'الشارة')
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
