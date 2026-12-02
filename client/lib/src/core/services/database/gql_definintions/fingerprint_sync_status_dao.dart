import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_sync_status/__generated__/queries.graphql.dart';
import 'package:graphql/client.dart';

class FingerprintSyncStatusDAO {
  final DatabaseService _db;

  FingerprintSyncStatusDAO({required this._db});

  Stream<DateTime?> streamLastSyncedAtOrNullIfNeverSynced() {
    return LiveQuery<DateTime?>(
      client: _db.graphQLClient,
      registry: _db.liveQueries,
      options: WatchQueryOptions(
        document: documentNodeQueryfingerprintSyncStatuses,
        operationName: 'fingerprintSyncStatuses',
        parserFn: (data) => Query_fingerprintSyncStatuses.fromJson(
          data,
        ).fingerprintSyncStatuses?.results?.firstOrNull?.lastSyncedAt.toLocal(),
      ),
    );
  }
}
