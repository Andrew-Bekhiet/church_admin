import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_bases/full_crud_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/meetings_listing_order.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/delete_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:graphql_flutter/graphql_flutter.dart' show MutationOptions;
import 'package:uuid/uuid.dart' show UuidValue;

class GroupsDAO extends FullCRUDDAO<Group> {
  @override
  late final StreamAllConfig<Group> baseStreamAllConfig = StreamAllConfig(
    document: documentNodeSubscriptionwatchAllGroups,
    transformRequest: _streamAllVarsConstructor,
  );
  @override
  late final StreamCountConfig<Group> baseStreamCountConfig =
      const StreamCountConfig(
        document: documentNodeSubscriptionwatchGroupsCount,
      );
  @override
  late final StreamSingleByIdConfig<Group> baseStreamSingleByIdConfig =
      StreamSingleByIdConfig(
        document: documentNodeSubscriptionwatchGroup,
        varsConstructor: _streamSingleByIdVarsConstructor,
      );
  @override
  late final DeleteSingleByIdConfig<Group> baseDeleteSingleByIdConfig =
      DeleteSingleByIdConfig(
        document: documentNodeMutationdeleteGroup,
        varsConstructor: _deleteSingleByIdVarsConstructor,
      );
  @override
  late final UpdateObjectConfig<Group> baseUpdateObjectConfig =
      UpdateObjectConfig(
        document: documentNodeMutationupdateGroup,
        varsConstructor: _updateGroupVarsConstructor,
      );
  @override
  late final CreateObjectConfig<Group> baseCreateObjectConfig =
      CreateObjectConfig(
        document: documentNodeMutationinsertGroup,
        varsConstructor: _createGroupVarsConstructor,
      );

  GroupsDAO({required super.db}) : super(fromJson: Group.fromJson);

  Json _streamAllVarsConstructor(
    PaginatableStreamRequest<Group, StreamableDAOParameters<Group>?> request,
  ) {
    final orderBy = request.param?.orderBy;

    return db.varsTransformer.transformrequestForPagination(
      request,
      overrideOrderBy: (orderBy?.isEmpty ?? true)
          ? [
              OrderBy(field: GroupFields().validity),
              OrderBy(field: GroupFields().name),
            ]
          : null,
    );
  }

  Future<void> changeDefaultMeeting({
    required String groupId,
    required String defaultMeetingId,
  }) async {
    final saved = await graphQLClient.mutateAndReturnParsedNullable(
      MutationOptions(
        document: documentNodeMutationupdateGroup,
        operationName: 'updateGroup',
        variables: Variables_Mutation_updateGroup(
          groupId: groupId.toUuid(),
          newGroup: Input_GroupsSetInput(
            defaultMeetingId: defaultMeetingId.toUuid(),
          ),
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(data, fromJson),
      ),
    );
    if (saved == null) throw ObjectUpdateNotSavedException(groupId);
  }

  Json _streamSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Subscription_watchGroup(
        id: id,
        meetingsOrderBy: MeetingsListingOrder.forMeetings,
      ).toJson();

  Json _createGroupVarsConstructor({required Group newObject}) =>
      Variables_Mutation_insertGroup(
        newGroup: newObject.toInsertInput(),
      ).toJson();

  Json _updateGroupVarsConstructor({
    required Group newObject,
    required Group oldObject,
  }) => Variables_Mutation_updateGroup(
    groupId: newObject.id.toUuid(),
    newGroup: newObject.toUpdateInput(oldObject: oldObject),
  ).toJson();

  Json _deleteSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Mutation_deleteGroup(groupId: id).toJson();
}
