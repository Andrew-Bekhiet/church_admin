import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/birthday_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:graphql/client.dart';

class PersonsNotificationsQueries {
  final DatabaseService db;

  DBGraphQLClient get graphQLClient => db.graphQLClient;

  const PersonsNotificationsQueries({required this.db});

  Future<Iterable<Person>> _getPersonsNames({
    List<Input_PersonsBoolExp>? where,
    int? limit,
  }) {
    return graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQuerypersonsNames,
        operationName: 'personsNames',
        variables: Variables_Query_personsNames(
          where: where,
          limit: limit,
        ).toJson(),
        parserFn: (data) => db.parser
            .parsePage(
              data,
              Person.fromJson,
              pageSize: limit ?? PaginatableStream.defaultPageSize,
            )
            .data,
      ),
    );
  }

  Future<Iterable<Person>> getPersonsConfessionWarning({
    required DateTime date,
  }) {
    return _getPersonsNames(
      where: [
        Input_PersonsBoolExp(
          confessionHistoryAggregate:
              Input_HistoryConfessionHistoryAggregateBoolExp(
                count: Input_historyConfessionHistoryAggregateBoolExpCount(
                  predicate: Input_IntComparisonExp(
                    $_neq: 0,
                  ),
                ),
              ),
          $_not: Input_PersonsBoolExp(
            confessionHistory: Input_HistoryConfessionHistoryBoolExp(
              dayId: Input_DateComparisonExp(
                $_gt: date,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<Iterable<Person>> getPersonsKodasWarning({
    required DateTime date,
  }) {
    return _getPersonsNames(
      where: [
        Input_PersonsBoolExp(
          kodasHistoryAggregate: Input_HistoryKodasHistoryAggregateBoolExp(
            count: Input_historyKodasHistoryAggregateBoolExpCount(
              predicate: Input_IntComparisonExp(
                $_neq: 0,
              ),
            ),
          ),
          $_not: Input_PersonsBoolExp(
            kodasHistory: Input_HistoryKodasHistoryBoolExp(
              dayId: Input_DateComparisonExp(
                $_gt: date,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<Iterable<Person>> getPersonsAttendanceWarning({
    required DateTime date,
  }) {
    return _getPersonsNames(
      where: [
        Input_PersonsBoolExp(
          attendanceHistoryAggregate:
              Input_HistoryAttendanceHistoryAggregateBoolExp(
                count: Input_historyAttendanceHistoryAggregateBoolExpCount(
                  predicate: Input_IntComparisonExp(
                    $_neq: 0,
                  ),
                ),
              ),
          $_not: Input_PersonsBoolExp(
            attendanceHistory: Input_HistoryAttendanceHistoryBoolExp(
              datetime: Input_TimestamptzComparisonExp(
                $_gt: date,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<Iterable<Person>> getPersonsVisitWarning({
    required DateTime date,
  }) {
    return _getPersonsNames(
      where: [
        Input_PersonsBoolExp(
          visitHistoryAggregate: Input_HistoryVisitHistoryAggregateBoolExp(
            count: Input_historyVisitHistoryAggregateBoolExpCount(
              predicate: Input_IntComparisonExp(
                $_neq: 0,
              ),
            ),
          ),
          $_not: Input_PersonsBoolExp(
            visitHistory: Input_HistoryVisitHistoryBoolExp(
              time: Input_TimestamptzComparisonExp(
                $_gt: date,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<Iterable<Person>> getBirthdayPersons({
    required DateTime date,
  }) {
    return _getPersonsNames(
      where: [
        Input_PersonsBoolExp(
          birthday: Input_StringComparisonExp(
            $_eq: BirthdayOperator.valueFormat.format(date),
          ),
        ),
      ],
    );
  }
}
