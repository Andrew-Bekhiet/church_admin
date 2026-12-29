import 'package:church_admin/src/core/services/database/gql_definintions/home/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/home/domain/models/home_search_results.dart';
import 'package:graphql/client.dart';

class HomeDAO {
  final DatabaseService db;

  HomeDAO({required this.db});

  Future<HomeSearchResults> searchAll(String query) {
    return db.graphQLClient.queryAndReturnParsed<HomeSearchResults>(
      QueryOptions(
        document: db.dataChecksDocuments.removeDataChecksIfDisabled(
          documentNodeQueryhomeSearch,
        ),
        variables: {'query': '%$query%'},
        parserFn: HomeSearchResults.fromJson,
      ),
    );
  }
}
