import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids/__generated__/mutations.graphql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids/__generated__/queries.graphql.dart';
import 'package:graphql/client.dart';

class FingerprintIdsDAO {
  static const String _employeeCodeTakenCode =
      'fingerprint/employee-code-taken';

  static PersonFingerprintId _fingerprintIdFrom(Json json) {
    final addedByUid = json['addedBy'] as String;

    return PersonFingerprintId(
      id: json['id'] as String,
      employeeCode: json['employeeCode'] as String,
      addedAt: const LocalDateTimeConverter().fromJson(
        json['addedAt'] as String,
      ),
      addedBy: switch (json['addedByUser']) {
        final Map<String, dynamic> user => User.fromJson(user),
        _ => User(uid: addedByUid, name: ''),
      },
    );
  }

  final DatabaseService _db;

  DBGraphQLClient get graphQLClient => _db.graphQLClient;

  FingerprintIdsDAO({required this._db});

  Stream<List<PersonFingerprintId>> streamOfPerson(String personId) {
    const document = documentNodeQuerypersonFingerprintIds;
    final parsePage = AshResultParser(document).page(_fingerprintIdFrom);

    return LiveQuery<List<PersonFingerprintId>>(
      client: graphQLClient,
      registry: _db.liveQueries,
      options: WatchQueryOptions(
        document: document,
        operationName: 'personFingerprintIds',
        variables: Variables_Query_personFingerprintIds(
          filter: Input_PersonFingerprintIdFilterInput(
            personId: Input_PersonFingerprintIdFilterPersonId(eq: personId),
          ),
          sort: [
            Input_PersonFingerprintIdSortInput(
              field: Enum_PersonFingerprintIdSortField.ADDED_AT,
              order: Enum_SortOrder.ASC,
            ),
            Input_PersonFingerprintIdSortInput(
              field: Enum_PersonFingerprintIdSortField.ID,
              order: Enum_SortOrder.ASC,
            ),
          ],
          first: AshPagination.maxPageSize,
        ).toJson(),
        parserFn: (data) => parsePage(data).items,
      ),
    );
  }

  Future<void> addEmployeeCode({
    required String personId,
    required String employeeCode,
  }) async {
    try {
      await graphQLClient.mutateAndReturnParsed(
        MutationOptions(
          document: documentNodeMutationaddPersonFingerprintId,
          operationName: 'addPersonFingerprintId',
          variables: Variables_Mutation_addPersonFingerprintId(
            input: Input_AddPersonFingerprintIdInput(
              personId: personId,
              employeeCode: employeeCode,
            ),
          ).toJson(),
          parserFn: AshResultParser(
            documentNodeMutationaddPersonFingerprintId,
          ).mutationResult(_fingerprintIdFrom),
        ),
      );
    } on BackendRejectedException catch (rejection) {
      if (rejection.code != _employeeCodeTakenCode) rethrow;

      throw FingerprintEmployeeCodeAlreadyLinkedException(
        employeeCode: employeeCode,
        upstreamMessage: rejection.message,
      );
    }
  }

  Future<void> remove(String fingerprintId) async {
    try {
      await graphQLClient.mutateAndReturnParsed(
        MutationOptions(
          document: documentNodeMutationremovePersonFingerprintId,
          operationName: 'removePersonFingerprintId',
          variables: Variables_Mutation_removePersonFingerprintId(
            id: fingerprintId,
          ).toJson(),
          parserFn: AshResultParser(
            documentNodeMutationremovePersonFingerprintId,
          ).mutationResult((result) => result['id'] as String),
        ),
      );
    } on BackendNotFoundException {
      throw FingerprintIdNotRemovedException(fingerprintId);
    } on BackendForbiddenException {
      throw FingerprintIdNotRemovedException(fingerprintId);
    }
  }
}
