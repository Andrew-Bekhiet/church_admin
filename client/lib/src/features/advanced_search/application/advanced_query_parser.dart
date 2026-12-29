import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';

class AdvancedQueryParser {
  final DatabaseService _db;

  const AdvancedQueryParser({required this._db});

  // Translating a query into a DAO stream is this class's job; moving it onto
  // AdvancedQuery would make the domain model build DAO streams
  // ignore: solid_lints/feature_envy
  PaginatableStreamBase<ViewableWithID> createPaginatableStream(
    AdvancedQuery query, [
    Stream<String?>? searchStream,
  ]) {
    final enabledQuery = _db.queryableFields.allowedPartOfQuery(query);
    final streamableDAO = switch (_db.daosByType[enabledQuery
        .queryableType
        .type]) {
      final StreamableDAO dao => dao,
      _ => throw StateError('Only a queryable type with a DAO is searchable'),
    };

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
