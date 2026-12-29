import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

/// Stands at the edge of the app: every request waits for a server that never
/// answers, so a test can use the real database service.
class UnansweredGraphQLClient extends DBGraphQLClient {
  UnansweredGraphQLClient()
    : super(
        connectivityStream: BehaviorSubject.seeded(true),
        link: Link.function((request, [forward]) => const Stream.empty()),
        cache: GraphQLCache(),
        autoChangeFetchPolicy: false,
      );
}
