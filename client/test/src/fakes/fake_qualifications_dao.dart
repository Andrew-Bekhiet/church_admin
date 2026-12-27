import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/qualifications_dao.dart';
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
