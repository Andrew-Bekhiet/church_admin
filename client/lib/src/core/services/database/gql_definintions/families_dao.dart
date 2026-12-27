import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/dao_bases/full_crud_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/data_check_free_documents.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families/family_insert_helper.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families/family_update_helper.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/delete_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/utils/enabled_filters.dart';
import 'package:church_admin/src/features/advanced_search/utils/enabled_order_bys.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:graphql/client.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class FamiliesDAO extends FullCRUDDAO<Family>
    with DataCheckFreeDocuments<Family> {
  @override
  final StreamAllConfig<Family> baseStreamAllConfig = const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllFamilies,
  );

  @override
  late final StreamCountConfig<Family> baseStreamCountConfig =
      const StreamCountConfig(
        document: documentNodeSubscriptionwatchFamiliesCount,
      );

  @override
  late final StreamSingleByIdConfig<Family> baseStreamSingleByIdConfig =
      StreamSingleByIdConfig(
        document: documentNodeSubscriptionwatchFamily,
        varsConstructor: _streamSingleByIdVarsConstructor,
      );

  @override
  late final DeleteSingleByIdConfig<Family> baseDeleteSingleByIdConfig =
      DeleteSingleByIdConfig(
        document: documentNodeMutationdeleteFamily,
        varsConstructor: _deleteSingleByIdVarsConstructor,
      );

  @override
  late final UpdateObjectConfig<Family> baseUpdateObjectConfig =
      UpdateObjectConfig(
        document: documentNodeMutationupdateFamily,
        varsConstructor: _updateFamilyVarsConstructor,
      );

  @override
  late final CreateObjectConfig<Family> baseCreateObjectConfig =
      CreateObjectConfig(
        document: documentNodeMutationinsertFamily,
        varsConstructor: _createFamilyVarsConstructor,
      );

  FamiliesDAO({required super.db}) : super(fromJson: Family.fromJson);

  Json _streamSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Subscription_watchFamily(id: id).toJson();

  Json _createFamilyVarsConstructor({required Family newObject}) =>
      FamilyInsertHelper(newFamily: newObject).variables.toJson();

  Json _updateFamilyVarsConstructor({
    required Family newObject,
    required Family oldObject,
  }) => FamilyUpdateHelper(
    newFamily: newObject,
    oldFamily: oldObject,
  ).variables.toJson();

  Json _deleteSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Mutation_deleteFamily(familyId: id).toJson();

  Future<Family?> updateFamily({
    required Family newFamily,
    required Family oldFamily,
  }) {
    final helper = FamilyUpdateHelper(
      newFamily: newFamily,
      oldFamily: oldFamily,
    );

    return graphQLClient.mutateAndReturnParsedNullable(
      MutationOptions(
        document: transformDocument(documentNodeMutationupdateFamily),
        operationName: 'updateFamily',
        variables: helper.variables.toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(data, Family.fromJson),
      ),
    );
  }

  Future<Family?> getFamilyRelatedFamilies({required String familyId}) {
    final queryOptions = QueryOptions(
      document: transformDocument(documentNodeQuerygetFamilyRelatedFamilies),
      operationName: 'getFamilyRelatedFamilies',
      variables: Variables_Query_getFamilyRelatedFamilies(
        familyId: familyId.toUuid(),
      ).toJson(),
      parserFn: (data) => db.parser.parseSingleOrNull(data, Family.fromJson),
    );

    return graphQLClient.queryAndReturnParsed(queryOptions);
  }

  PaginatableStreamBase<Family> streamAllWithAddresses({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
  }) {
    final streamAllConfig = baseStreamAllConfig.copyWith(
      document: documentNodeSubscriptionwatchAllFamiliesWithAddresses,
      operationName: 'watchAllFamiliesWithAddresses',
    );

    return PaginatableStream(
      parametersStream: Rx.combineLatest3(
        searchQuery ?? Stream.value(null),
        where ?? Stream.value(null),
        orderBy ?? Stream.value(null),
        (search, where, orderBy) => StreamableDAOParameters<Family>(
          search: search,
          where: where?.whereEnabled(),
          orderBy: orderBy?.whereEnabled(),
        ),
      ),
      factory: (request) => _streamAllFactory(streamAllConfig, request),
    );
  }

  Stream<PaginatableStreamResponse<Family>> _streamAllFactory(
    StreamAllConfig<Family> streamAllConfig,
    PaginatableStreamRequest<Family, StreamableDAOParameters<Family>?> request,
  ) => graphQLClient.subscribeAndReturnParsed(
    streamAllConfig.operationOptions ??
        SubscriptionOptions(
          document: transformDocument(streamAllConfig.document),
          operationName: streamAllConfig.effectiveOperationName,
          variables:
              streamAllConfig.variables ??
              streamAllConfig.transformRequest?.call(request) ??
              db.varsTransformer.transformrequestForPagination<Family>(request),
          parserFn:
              streamAllConfig.parserFn ??
              ((data) => db.parser.parsePage(
                data,
                fromJson,
                pageSize: request.pageSize,
              )),
        ),
  );
}
