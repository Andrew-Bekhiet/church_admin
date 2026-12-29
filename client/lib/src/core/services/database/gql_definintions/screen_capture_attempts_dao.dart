import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/screen_capture_attempts/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/screen_capture/domain/models/screen_capture_kind.dart';
import 'package:graphql/client.dart';

class ScreenCaptureAttemptsDAO {
  final DatabaseService _db;
  DBGraphQLClient get graphQLClient => _db.graphQLClient;
  ScreenCaptureAttemptsDAO({required this._db});

  Future<void> recordAttempt(ScreenCaptureKind kind) async {
    await graphQLClient.mutate(
      MutationOptions(
        document: documentNodeMutationrecordScreenCaptureAttempt,
        operationName: 'recordScreenCaptureAttempt',
        variables: Variables_Mutation_recordScreenCaptureAttempt(
          captureKind: kind.value,
        ).toJson(),
      ),
    );
  }
}
