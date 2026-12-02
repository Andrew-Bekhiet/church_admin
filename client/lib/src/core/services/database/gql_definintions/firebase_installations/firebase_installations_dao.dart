import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/firebase_installations/__generated__/mutations.graphql.dart';
import 'package:graphql/client.dart' show FetchPolicy, MutationOptions;

class FirebaseInstallationsDAO {
  final DatabaseService _db;

  DBGraphQLClient get graphQLClient => _db.graphQLClient;

  FirebaseInstallationsDAO({required this._db});

  /// Whether the signed-in user now owns this device's installation ID;
  /// `false` when a later session of another user holds it.
  Future<bool> registerFirebaseInstallation(String installationId) {
    const document = documentNodeMutationregisterFirebaseInstallation;

    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: document,
        operationName: 'registerFirebaseInstallation',
        fetchPolicy: FetchPolicy.noCache,
        variables: Variables_Mutation_registerFirebaseInstallation(
          input: Input_RegisterFirebaseInstallationInput(
            installationId: installationId,
          ),
        ).toJson(),
        parserFn: AshResultParser(
          document,
        ).actionResult((value) => value == true),
      ),
      autoChangeFetchPolicy: false,
    );
  }
}
