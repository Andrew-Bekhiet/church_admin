import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/data_analysis/data/models/aggregate_data.dart';
import 'package:church_admin/src/features/data_analysis/data/models/history_aggregate_data.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/families/domain/models/church.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/families/domain/models/martial_status.dart';
import 'package:church_admin/src/features/families/domain/models/person_type.dart';
import 'package:church_admin/src/features/families/domain/models/relationships/families_families.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/father.dart';
import 'package:church_admin/src/features/people/domain/models/hobby.dart';
import 'package:church_admin/src/features/people/domain/models/job.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_state.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/classes_persons.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_groups.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_hobbies.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_services.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_tags.dart';
import 'package:church_admin/src/features/people/domain/models/school.dart';
import 'package:church_admin/src/features/people/domain/models/shammas_level.dart';
import 'package:church_admin/src/features/people/domain/models/tag.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/district.dart';
import 'package:church_admin/src/features/places/domain/models/relationships/areas_streets.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/relationships/users_permissions_rel.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';

part 'advanced_queries_metadata.g.dart';

@GenerateQueryablesRegistery()
final class AdvancedQueriesMetadata extends _$AdvancedQueriesMetadata {
  static final _instance = AdvancedQueriesMetadata._();

  @override
  List<QueryableType<Object>> get allQueryables => {
    person,
    service,
    $class,
    group,
    family,
    store,
    street,
    area,
    user,
    meeting,
    church,
    college,
    district,
    father,
    hobby,
    job,
    personState,
    personType,
    qualification,
    school,
    shammasLevel,
    studyYear,
    tag,
    ...super.allQueryables,
  }.toList();

  factory AdvancedQueriesMetadata() => _instance;

  AdvancedQueriesMetadata._();
}
