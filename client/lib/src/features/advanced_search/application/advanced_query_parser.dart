import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';

class AdvancedQueryParser {
  const AdvancedQueryParser();

  // Translating a query into a DAO stream is this class's job; moving it onto
  // AdvancedQuery would make the domain model build DAO streams
  // ignore: solid_lints/feature_envy
  PaginatableStreamBase<ViewableWithID> createPaginatableStream(
    AdvancedQuery query, [
    Stream<String?>? searchStream,
  ]) {
    final enabledQuery = query.withEnabledFields();
    final streamableDAO =
        enabledQuery.queryableType.dao ??
        (throw StateError('Only a queryable type with a DAO is searchable'));

    return streamableDAO.streamAllWithConfig(
      overrideTotalLimit: enabledQuery.limit,
      streamAllConfig: streamableDAO.baseStreamAllConfig,
      streamCountConfig: streamableDAO.baseStreamCountConfig,
      searchQuery: searchStream,
      where: Stream.value([
        Filter(
          const DotField(),
          enabledQuery.logicalOperator,
          enabledQuery.filters,
        ),
      ]),
      orderBy: Stream.value(enabledQuery.orderBy),
    );
  }
}
