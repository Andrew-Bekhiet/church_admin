import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeStudyYearsDAO extends Fake implements StudyYearsDAO {
  List<StudyYear> studyYears;
  Stream<List<Filter>>? requestedFilters;

  FakeStudyYearsDAO({this.studyYears = const []});

  @override
  PaginatableStreamBase<StudyYear> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
    int? overrideTotalLimit,
  }) {
    requestedFilters = where;

    return PaginatableStream.simple(
      factory: (_) => Stream.value(
        PaginatableStreamResponse(
          data: studyYears,
          totalCount: studyYears.length,
        ),
      ),
    );
  }
}
