import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines_dao.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_object_writes.dart';

class FakeDisciplinesDAO extends Fake
    with FakeObjectWrites<Discipline>
    implements DisciplinesDAO {
  List<Discipline> disciplines = const [];

  @override
  PaginatableStreamBase<Discipline> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) => PaginatableStream<Discipline, List<Filter>>(
    parametersStream: where ?? Stream.value(const []),
    factory: (request) => Stream.value(
      PaginatableStreamResponse(
        data: [
          for (final discipline in [...disciplines, ...createdObjects])
            if ((request.param ?? const []).every(
              (filter) => _passes(discipline, filter),
            ))
              discipline,
        ],
      ),
    ),
  );

  bool _passes(Discipline discipline, Filter filter) => switch (filter) {
    Filter(
      operator: LogicalOperator.or,
      value: final List<Filter> alternatives,
    ) =>
      alternatives.any((alternative) => _passes(discipline, alternative)),

    Filter(
      operator: MultiSelectOperator.anyOf,
      :final field,
      value: final List<Object> allowed,
    ) =>
      allowed.contains(field.getValue(discipline)),

    _ => throw UnimplementedError('$filter'),
  };
}
