import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';

import 'fake_object_writes.dart';

class FakeDisciplinesDAO extends Fake
    with FakeObjectWrites<Discipline>
    implements DisciplinesDAO {
  final List<Discipline> disciplines;

  FakeDisciplinesDAO({this.disciplines = const []});

  @override
  PaginatableStreamBase<Discipline> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) => PaginatableStream.simple(
    factory: (_) => Rx.combineLatest2(
      searchQuery ?? Stream.value(null),
      where ?? Stream.value(const <Filter>[]),
      (search, filters) => PaginatableStreamResponse(
        data: [
          for (final discipline in [...disciplines, ...createdObjects])
            if (discipline.name.contains(search ?? '') &&
                filters.every((filter) => _passes(discipline, filter)))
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
