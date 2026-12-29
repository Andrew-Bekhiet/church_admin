import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/data_check_free_documents.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/person_already_linked_exception.dart';
import 'package:church_admin/src/features/user_management/domain/user_update.dart';
import 'package:graphql/client.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class UsersDAO extends DAOBase<User>
    with StreamableDAO<User>, DataCheckFreeDocuments<User> {
  @override
  late final StreamAllConfig<User> baseStreamAllConfig = StreamAllConfig(
    document: documentNodeSubscriptionwatchAllUsers,
    transformRequest: _streamAllVarsConstructor,
  );
  @override
  late final StreamCountConfig<User> baseStreamCountConfig =
      const StreamCountConfig(
        document: documentNodeSubscriptionwatchAuthUsersDataCount,
      );
  @override
  late final StreamSingleByIdConfig<User> baseStreamSingleByIdConfig =
      const StreamSingleByIdConfig(document: documentNodeSubscriptionwatchUser);

  UsersDAO({required super.db}) : super(fromJson: User.fromJson);

  Json _streamAllVarsConstructor(
    PaginatableStreamRequest<User, StreamableDAOParameters<User>?> request,
  ) {
    final orderBy = request.param?.orderBy;

    return db.varsTransformer.transformrequestForPagination(
      request,
      overrideOrderBy: [
        ...?orderBy,
        OrderBy(field: UserFields().name),
      ],
    );
  }

  Json _streamSingleByIdVarsConstructor({
    required UuidValue id,
    bool fullData = false,
  }) => Variables_Subscription_watchUser(uid: id, fullData: fullData).toJson();

  @override
  Stream<User?> streamSingleById({
    required String id,
    bool fullData = false,
  }) {
    return streamSingleByIdWithConfig(
      id: id,
      streamSingleByIdConfig: baseStreamSingleByIdConfig.copyWith(
        variables: _streamSingleByIdVarsConstructor(
          id: id.toUuid(),
          fullData: fullData,
        ),
      ),
    );
  }

  Future<void> updateUser(UserUpdate update) async {
    if (!update.hasChanges) return;

    final result = await graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: transformDocument(documentNodeMutationupdateUser),
        operationName: 'updateUser',
        variables: Variables_Mutation_updateUser(
          uid: update.uid.toUuid(),
          $set: Input_AuthUsersDataSetInput.fromJson({
            if (update.name case final name?) 'name': name,
            if (update.email case final email?)
              'email': email.isEmpty ? null : email,
          }),
          updateUser: update.name != null || update.email != null,
          linkPersonId: update.linkPersonId?.toUuid(),
          linkPerson: update.linkPersonId != null,
          unlinkPersonId: update.unlinkPersonId?.toUuid(),
          unlinkPerson: update.unlinkPersonId != null,
        ).toJson(),
        parserFn: Mutation_updateUser.fromJson,
      ),
    );

    if (update.linkPersonId case final personId?
        when result.link?.affectedRows != 1) {
      if (update.unlinkPersonId case final unlinkedPersonId?
          when result.unlink?.affectedRows == 1) {
        await updateUser(
          UserUpdate(uid: update.uid, linkPersonId: unlinkedPersonId),
        );
      }

      throw PersonAlreadyLinkedException(personId);
    }
  }
}
