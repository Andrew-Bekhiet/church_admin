import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/qualifications_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeQualificationsDAO extends Fake implements QualificationsDAO {
  final List<Qualification> qualifications;

  FakeQualificationsDAO({this.qualifications = const []});

  @override
  PaginatableStreamBase<Qualification> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
    int? overrideTotalLimit,
  }) => PaginatableStream.simple(
    factory: (_) => Stream.value(
      PaginatableStreamResponse(
        data: qualifications,
        totalCount: qualifications.length,
      ),
    ),
  );
}
