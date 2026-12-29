import 'package:church_admin/src/core/services/database/arranged_list_document.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:gql/ast.dart';
import 'package:meta/meta.dart';

abstract class DAOBase<T extends ViewableWithID> {
  final DatabaseService db;

  @protected
  final T Function(Json json) fromJson;

  DBGraphQLClient get graphQLClient => db.graphQLClient;
  const DAOBase({
    required this.db,
    required this.fromJson,
  });

  @protected
  @mustCallSuper
  DocumentNode transformDocument(
    DocumentNode document, {
    StreamableDAOParameters<T>? parameters,
  }) =>
      ArrangedListDocument(
        document,
      ).arrangedBy(
        parameters?.arrangement ?? const ListArrangement(orderBy: []),
      );
}
