import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/colleges_dao.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCollegesDAO extends Fake implements CollegesDAO {
  final List<College> colleges;

  FakeCollegesDAO({this.colleges = const []});

  @override
  PaginatableStreamBase<College> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) => PaginatableStream.simple(
    factory: (_) => Stream.value(PaginatableStreamResponse(data: colleges)),
  );
}
