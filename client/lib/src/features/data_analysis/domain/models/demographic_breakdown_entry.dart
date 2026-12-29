import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';

typedef DemographicBreakdownEntry = ({
  int? studyYearId,
  String? studyYearName,
  Gender gender,
  int personsCount,
  int servantsCount,
  int totalCount,
});
