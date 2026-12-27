import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/models/viewables_enum.dart';
import 'package:church_admin/src/core/services/database/data_checks_document_transformer.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/history/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/history/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/attendance/domain/kodas_change_rejected_exception.dart';
import 'package:church_admin/src/features/attendance/domain/models/kodas_record.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:gql/ast.dart';
import 'package:graphql/client.dart';

class HistoryDAO {
  final DatabaseService db;

  DBGraphQLClient get graphQLClient => db.graphQLClient;

  HistoryDAO({required this.db});

  PaginatableStreamBase<LastRecordedByInfo> _paginateHistory({
    required DocumentNode document,
    required String operationName,
    required Map<String, dynamic> Function(
      PaginatableStreamRequest<LastRecordedByInfo, void> request,
    )
    variables,
  }) => PaginatableStream<LastRecordedByInfo, void>.simple(
    factory: (request) => graphQLClient.subscribeAndReturnParsed(
      SubscriptionOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          document,
        ),
        operationName: operationName,
        variables: variables(request),
        parserFn: (data) => db.parser.parsePage(
          data,
          LastRecordedByInfo.fromJson,
          pageSize: request.pageSize,
        ),
      ),
    ),
  );

  PaginatableStreamBase<LastRecordedByInfo>
  paginateEditHistory<T extends Viewable>({
    required String id,
  }) => _paginateHistory(
    document: documentNodeSubscriptioneditHistory,
    operationName: 'editHistory',
    variables: (request) => Variables_Subscription_editHistory(
      limit: request.pageSize,
      where: [
        Input_HistoryEditHistoryBoolExp(
          table: Input_NameComparisonExp(
            $_eq: ViewablesEnum.from<T>().toPluralString(),
          ),
        ),
        Input_HistoryEditHistoryBoolExp(
          recordId: Input_UuidComparisonExp($_eq: id.toUuid()),
        ),
        if (request.cursor case final cursor?)
          Input_HistoryEditHistoryBoolExp(
            time: Input_TimestamptzComparisonExp($_lt: cursor.time),
          ),
      ],
    ).toJson(),
  );

  PaginatableStreamBase<LastRecordedByInfo>
  paginateVisitHistory<T extends Viewable>({
    required String id,
    bool fatherVisit = false,
  }) => _paginateHistory(
    document: documentNodeSubscriptionvisitHistory,
    operationName: 'visitHistory',
    variables: (request) => Variables_Subscription_visitHistory(
      limit: request.pageSize,
      where: [
        Input_HistoryVisitHistoryBoolExp(
          table: Input_NameComparisonExp(
            $_eq: ViewablesEnum.from<T>().toPluralString(),
          ),
        ),
        Input_HistoryVisitHistoryBoolExp(
          recordId: Input_UuidComparisonExp($_eq: id.toUuid()),
        ),
        Input_HistoryVisitHistoryBoolExp(
          isFatherVisit: Input_BooleanComparisonExp($_eq: fatherVisit),
        ),
        if (request.cursor case final cursor?)
          Input_HistoryVisitHistoryBoolExp(
            time: Input_TimestamptzComparisonExp($_lt: cursor.time),
          ),
      ],
    ).toJson(),
  );

  PaginatableStreamBase<LastRecordedByInfo> paginatePersonCallHistory({
    required String personId,
  }) => _paginateHistory(
    document: documentNodeSubscriptionpersonCallHistory,
    operationName: 'personCallHistory',
    variables: (request) => Variables_Subscription_personCallHistory(
      personId: personId.toUuid(),
      limit: request.pageSize,
      where: [
        if (request.cursor case final cursor?)
          Input_HistoryCallHistoryBoolExp(
            time: Input_TimestamptzComparisonExp($_lt: cursor.time),
          ),
      ],
    ).toJson(),
  );

  PaginatableStreamBase<LastRecordedByInfo> paginatePersonConfessionHistory({
    required String personId,
  }) => _paginateHistory(
    document: documentNodeSubscriptionpersonConfessionHistory,
    operationName: 'personConfessionHistory',
    variables: (request) => Variables_Subscription_personConfessionHistory(
      personId: personId.toUuid(),
      limit: request.pageSize,
      where: [
        if (request.cursor case final cursor?)
          Input_HistoryConfessionHistoryBoolExp(
            dayId: Input_DateComparisonExp($_lt: cursor.time),
          ),
      ],
    ).toJson(),
  );

  PaginatableStreamBase<LastRecordedByInfo> paginatePersonKodasHistory({
    required String personId,
  }) => _paginateHistory(
    document: documentNodeSubscriptionpersonKodasHistory,
    operationName: 'personKodasHistory',
    variables: (request) => Variables_Subscription_personKodasHistory(
      personId: personId.toUuid(),
      limit: request.pageSize,
      where: [
        if (request.cursor case final cursor?)
          Input_HistoryKodasHistoryBoolExp(
            dayId: Input_DateComparisonExp($_lt: cursor.time),
          ),
      ],
    ).toJson(),
  );

  PaginatableStreamBase<LastRecordedByInfo> paginatePersonVisitHistory({
    required String personId,
  }) => _paginateHistory(
    document: documentNodeSubscriptionpersonVisitHistory,
    operationName: 'personVisitHistory',
    variables: (request) => Variables_Subscription_personVisitHistory(
      personId: personId.toUuid(),
      limit: request.pageSize,
      where: [
        if (request.cursor case final cursor?)
          Input_HistoryVisitHistoryBoolExp(
            time: Input_TimestamptzComparisonExp($_lt: cursor.time),
          ),
      ],
    ).toJson(),
  );

  PaginatableStreamBase<LastRecordedByInfo> paginateFamilyVisitHistory({
    required String familyId,
    bool fatherVisit = false,
  }) {
    return paginateVisitHistory<Family>(
      id: familyId,
      fatherVisit: fatherVisit,
    );
  }

  Future<Person?> updatePersonLastCall({
    required String personId,
    required DateTime lastCall,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationinsertPersonLastCall,
        ),
        operationName: 'insertPersonLastCall',
        variables: Variables_Mutation_insertPersonLastCall(
          personId: personId.toUuid(),
          lastCall: lastCall,
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(
          data,
          (data) => db.parser.parseSingleOrNull(data, Person.fromJson),
        ),
      ),
    );
  }

  Future<Person?> updatePersonLastConfession({
    required String personId,
    required DateTime lastConfession,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationinsertPersonLastConfession,
        ),
        operationName: 'insertPersonLastConfession',
        variables: Variables_Mutation_insertPersonLastConfession(
          personId: personId.toUuid(),
          lastConfession: lastConfession,
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(
          data,
          (data) => db.parser.parseSingleOrNull(data, Person.fromJson),
        ),
      ),
    );
  }

  Stream<List<KodasRecord>> streamDayKodas({required DateTime day}) {
    return graphQLClient.subscribeAndReturnParsed(
      SubscriptionOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeSubscriptionwatchDayKodas,
        ),
        operationName: 'watchDayKodas',
        variables: Variables_Subscription_watchDayKodas(day: day).toJson(),
        parserFn: (data) => Subscription_watchDayKodas.fromJson(
          data,
        ).historyKodasHistory.map(KodasRecord.fromFragment).toList(),
      ),
    );
  }

  Future<KodasRecord?> recordKodas({
    required String personId,
    required DateTime day,
  }) {
    return graphQLClient.mutateAndReturnParsedNullable(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationrecordKodas,
        ),
        operationName: 'recordKodas',
        variables: Variables_Mutation_recordKodas(
          personId: personId.toUuid(),
          day: day,
        ).toJson(),
        parserFn: (data) => switch (Mutation_recordKodas.fromJson(
          data,
        ).insertHistoryKodasHistoryOne) {
          final inserted? => KodasRecord.fromFragment(inserted),
          null => null,
        },
      ),
    );
  }

  Future<KodasRecord> deleteKodas({required String kodasRecordId}) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationdeleteKodas,
        ),
        operationName: 'deleteKodas',
        variables: Variables_Mutation_deleteKodas(
          id: kodasRecordId.toUuid(),
        ).toJson(),
        parserFn: (data) => switch (Mutation_deleteKodas.fromJson(
          data,
        ).deleteHistoryKodasHistoryByPk) {
          final deleted? => KodasRecord.fromFragment(deleted),
          null => throw const KodasChangeRejectedException(),
        },
      ),
    );
  }

  Future<LastRecordedByInfo?> updatePersonLastVisit({
    required String personId,
    required DateTime lastVisit,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationinsertPersonLastVisit,
        ),
        operationName: 'insertPersonLastVisit',
        variables: Variables_Mutation_insertPersonLastVisit(
          personId: personId.toUuid(),
          lastVisit: lastVisit,
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(
          data,
          (data) =>
              db.parser.parseSingleOrNull(data, LastRecordedByInfo.fromJson),
        ),
      ),
    );
  }

  Future<LastRecordedByInfo?> updateFamilyLastVisit({
    required String familyId,
    required DateTime lastVisit,
    bool isFatherVisit = false,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationinsertFamilyLastVisit,
        ),
        operationName: 'insertFamilyLastVisit',
        variables: Variables_Mutation_insertFamilyLastVisit(
          familyId: familyId.toUuid(),
          lastVisit: lastVisit,
          isFatherVisit: isFatherVisit,
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(
          data,
          (data) =>
              db.parser.parseSingleOrNull(data, LastRecordedByInfo.fromJson),
        ),
      ),
    );
  }

  Future<LastRecordedByInfo?> updateStreetLastVisit({
    required String streetId,
    required DateTime lastVisit,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: DataChecksDocumentTransformer.removeDataChecksIfDisabled(
          documentNodeMutationinsertStreetLastVisit,
        ),
        operationName: 'insertStreetLastVisit',
        variables: Variables_Mutation_insertStreetLastVisit(
          streetId: streetId.toUuid(),
          lastVisit: lastVisit,
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(
          data,
          (data) =>
              db.parser.parseSingleOrNull(data, LastRecordedByInfo.fromJson),
        ),
      ),
    );
  }
}
