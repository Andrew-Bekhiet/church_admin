import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';

extension StudyYearsByOrder on List<Fragment_StudyYear> {
  Map<int, Fragment_StudyYear> get byOrder => {
    for (final studyYear in this) studyYear.order: studyYear,
  };
}
