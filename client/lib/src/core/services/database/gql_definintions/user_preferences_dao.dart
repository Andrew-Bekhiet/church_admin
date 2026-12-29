import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_preferences/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_preferences/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:graphql/client.dart';

class UserPreferencesDAO {
  final DatabaseService _db;
  DBGraphQLClient get graphQLClient => _db.graphQLClient;
  UserPreferencesDAO({required this._db});

  Future<Fragment_UserPreferences?> updatePreferences({
    required String uid,
    Input_UsersPreferencesSetInput? set,
    Input_UsersPreferencesAppendInput? append,
  }) {
    return graphQLClient.mutateAndReturnParsedNullable(
      MutationOptions(
        document: documentNodeMutationupdateUserPreferences,
        operationName: 'updateUserPreferences',
        variables: Variables_Mutation_updateUserPreferences(
          uid: uid.toUuid(),
          $set: set,
          append: append,
        ).toJson(),
        parserFn: (json) => Mutation_updateUserPreferences.fromJson(
          json,
        ).updateUsersPreferencesByPk,
      ),
    );
  }
}
