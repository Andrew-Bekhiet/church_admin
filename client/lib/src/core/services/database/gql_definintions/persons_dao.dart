import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_bases/full_crud_dao.dart';
import 'package:church_admin/src/core/services/database/data_check_free_documents.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/person_insert_helper.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/person_update_helper.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/persons_notifications_queries.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/delete_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_options.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/maps/data/models/persons_geolocations_response.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:graphql/client.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class PersonsDAO extends FullCRUDDAO<Person>
    with DataCheckFreeDocuments<Person> {
  late final notificationsQueries = PersonsNotificationsQueries(db: db);

  @override
  late final StreamAllConfig<Person> baseStreamAllConfig =
      const StreamAllConfig(
        document: documentNodeSubscriptionwatchAllPersons,
      );
  @override
  late final StreamCountConfig<Person> baseStreamCountConfig =
      const StreamCountConfig(
        document: documentNodeSubscriptionwatchPersonsCount,
      );
  @override
  final StreamSingleByIdConfig<Person> baseStreamSingleByIdConfig =
      const StreamSingleByIdConfig(
        document: documentNodeSubscriptionwatchPerson,
      );
  @override
  late final DeleteSingleByIdConfig<Person> baseDeleteSingleByIdConfig =
      DeleteSingleByIdConfig(
        document: documentNodeMutationdeletePerson,
        varsConstructor: _deleteSingleByIdVarsConstructor,
      );
  @override
  late final UpdateObjectConfig<Person> baseUpdateObjectConfig =
      UpdateObjectConfig(
        document: documentNodeMutationupdatePerson,
        varsConstructor: _updatePersonVarsConstructor,
        parserFn: (data) =>
            db.parser.parseSingleOrNull(data, fromJson, 'updatePersonsByPk'),
      );
  @override
  late final CreateObjectConfig<Person> baseCreateObjectConfig =
      CreateObjectConfig(
        document: documentNodeMutationinsertPerson,
        varsConstructor: _createPersonVarsConstructor,
        parserFn: (data) =>
            db.parser.parseSingle(data, fromJson, 'insertPersonsOne'),
      );

  PersonsDAO({required super.db}) : super(fromJson: Person.fromJson);

  Json _streamSingleByIdVarsConstructor({
    required UuidValue id,
    int? servicesLimit = 6,
    int? classesLimit = 6,
    int? groupsLimit = 6,
  }) => Variables_Subscription_watchPerson(
    id: id,
    servicesLimit: servicesLimit,
    classesLimit: classesLimit,
    groupsLimit: groupsLimit,
  ).toJson();

  Json _createPersonVarsConstructor({required Person newObject}) =>
      PersonInsertHelper(newPerson: newObject).variables.toJson();

  Json _updatePersonVarsConstructor({
    required Person newObject,
    required Person oldObject,
  }) => PersonUpdateHelper(
    newPerson: newObject,
    oldPerson: oldObject,
  ).variables.toJson();

  Json _deleteSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Mutation_deletePerson(personId: id).toJson();

  @override
  Stream<Person?> streamSingleById({
    required String id,
    int? servicesLimit = 6,
    int? classesLimit = 6,
    int? groupsLimit = 6,
  }) {
    return streamSingleByIdWithConfig(
      id: id,
      streamSingleByIdConfig: baseStreamSingleByIdConfig.copyWith(
        variables: _streamSingleByIdVarsConstructor(
          id: id.toUuid(),
          servicesLimit: servicesLimit,
          classesLimit: classesLimit,
          groupsLimit: groupsLimit,
        ),
      ),
    );
  }

  Future<Person?> personServicesClassesGroups({required String personId}) {
    final queryOptions = QueryOptions(
      document: transformDocument(documentNodeQuerypersonServicesClassesGroups),
      operationName: 'personServicesClassesGroups',
      variables: Variables_Query_personServicesClassesGroups(
        id: personId.toUuid(),
      ).toJson(),
      parserFn: (data) => db.parser.parseSingleOrNull(data, Person.fromJson),
    );

    return graphQLClient.queryAndReturnParsed(queryOptions);
  }

  Future<List<Person>> personsPhoneContacts({
    required Iterable<String> personsIds,
  }) {
    final queryOptions = QueryOptions(
      document: transformDocument(documentNodeQuerypersonsPhoneContacts),
      operationName: 'personsPhoneContacts',
      variables: Variables_Query_personsPhoneContacts(
        ids: personsIds.map((id) => id.toUuid()).toList(),
      ).toJson(),
      parserFn: (data) => db.parser.parseList(data, Person.fromJson),
    );

    return graphQLClient.queryAndReturnParsed(queryOptions, onlineFirst: true);
  }

  Future<PersonsGeolocationsResponse?> personsGeolocations({
    required GeomapOptions options,
    String? personId,
  }) {
    final GeomapOptions(:layers) = options;
    final areasIds = options.selectedAreas.map((e) => e.id.toUuid()).toList();
    final streetsIds = options.selectedStreets
        .map((e) => e.id.toUuid())
        .toList();
    final familiesIds = options.selectedFamilies
        .map((e) => e.id.toUuid())
        .toList();
    final storesIds = options.selectedStores.map((e) => e.id.toUuid()).toList();
    final servicesIds = options.selectedServices
        .map((e) => e.id.toUuid())
        .toList();
    final classesIds = options.selectedClasses
        .map((e) => e.id.toUuid())
        .toList();
    final groupsIds = options.selectedGroups.map((e) => e.id.toUuid()).toList();

    final queryOptions = QueryOptions(
      document: transformDocument(documentNodeQuerypersonsGeolocations),
      operationName: 'personsGeolocations',
      variables: Variables_Query_personsGeolocations(
        getAreas: layers.contains(GeoMapLayer.areas),
        getStreets: layers.contains(GeoMapLayer.streets),
        getFamilies: layers.contains(GeoMapLayer.families),
        getStores: layers.contains(GeoMapLayer.stores),
        getPersons: layers.contains(GeoMapLayer.persons),
        areasIds: areasIds,
        familiesIds: familiesIds,
        storesIds: storesIds,
        streetsIds: streetsIds,
        personsConditions: [
          if (personId != null)
            Input_PersonsBoolExp(
              id: Input_UuidComparisonExp($_eq: personId.toUuid()),
            ),
          if (areasIds.isNotEmpty ||
              streetsIds.isNotEmpty ||
              familiesIds.isNotEmpty)
            Input_PersonsBoolExp(
              address: Input_AddressesBoolExp(
                $_or: [
                  if (areasIds.isNotEmpty)
                    Input_AddressesBoolExp(
                      areaId: Input_UuidComparisonExp($_in: areasIds),
                    ),
                  if (streetsIds.isNotEmpty)
                    Input_AddressesBoolExp(
                      streetId: Input_UuidComparisonExp($_in: streetsIds),
                    ),
                  if (familiesIds.isNotEmpty)
                    Input_AddressesBoolExp(
                      familyId: Input_UuidComparisonExp($_in: familiesIds),
                    ),
                ],
              ),
            ),
          if (servicesIds.isNotEmpty ||
              classesIds.isNotEmpty ||
              groupsIds.isNotEmpty)
            Input_PersonsBoolExp(
              $_or: [
                if (servicesIds.isNotEmpty)
                  Input_PersonsBoolExp(
                    services: Input_PersonsServicesBoolExp(
                      serviceId: Input_UuidComparisonExp($_in: servicesIds),
                    ),
                  ),
                if (classesIds.isNotEmpty)
                  Input_PersonsBoolExp(
                    classes: Input_ClassesPersonsBoolExp(
                      classId: Input_UuidComparisonExp($_in: classesIds),
                    ),
                  ),
                if (groupsIds.isNotEmpty)
                  Input_PersonsBoolExp(
                    groups: Input_PersonsGroupsBoolExp(
                      groupId: Input_UuidComparisonExp($_in: groupsIds),
                    ),
                  ),
              ],
            ),
        ],
      ).toJson(),
      queryRequestTimeout: const Duration(seconds: 30),
      parserFn: PersonsGeolocationsResponse.fromJson,
    );

    return graphQLClient.queryAndReturnParsedNullable(queryOptions);
  }

  Future<Person?> getPersonAnalysis({
    required String personId,
    required PersonAnalysisOptions options,
  }) {
    final queryOptions = QueryOptions(
      errorPolicy: ErrorPolicy.all,
      document: transformDocument(documentNodeQuerypersonHistoryAnalysis),
      operationName: 'personHistoryAnalysis',
      variables: Variables_Query_personHistoryAnalysis(
        personId: personId.toUuid(),
        dateFrom: options.dateRange.start,
        dateTo: options.dateRange.end,
        timeFrom: options.dateRange.start,
        timeTo: options.dateRange.end,
        confessionHistory: options.confessionAnalysis,
        kodasHistory: options.kodasAnalysis,
        callHistory: options.callHistoryAnalysis,
        visitHistory: options.visitHistoryAnalysis,
        editHistory: options.editHistoryAnalysis,
      ).toJson(),
      parserFn: (data) => db.parser.parseSingleOrNull(data, Person.fromJson),
    );

    return graphQLClient.queryAndReturnParsedNullable(queryOptions);
  }

  Future<Person?> updatePersonSpiritData({
    required String personId,
    required DateTime lastConfession,
    required DateTime lastKodas,
  }) {
    return graphQLClient.mutateAndReturnParsedNullable(
      MutationOptions(
        document: transformDocument(documentNodeMutationupdatePersonSpiritData),
        operationName: 'updatePersonSpiritData',
        variables: Variables_Mutation_updatePersonSpiritData(
          personId: personId.toUuid(),
          lastKodas: lastKodas,
          lastConfession: lastConfession,
        ).toJson(),
        parserFn: (data) {
          final value =
              data.values
                      .whereType<Map<Object?, Object?>?>()
                      .lastOrNull?['person']
                  as Map<Object?, Object?>?;
          if (value == null) return null;

          return Person.fromJson(value.cast<String, Object?>());
        },
      ),
    );
  }
}
