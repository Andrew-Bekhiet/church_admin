import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class StudyYearsDAO extends DAOBase<StudyYear> with StreamableDAO<StudyYear> {
  @override
  StreamAllConfig<StudyYear> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllStudyYears,
  );

  @override
  StreamSingleByIdConfig<StudyYear> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  StudyYearsDAO({
    required super.db,
  }) : super(fromJson: StudyYear.fromJson);

  @override
  PaginatableStreamBase<StudyYear> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
    int? overrideTotalLimit,
  }) {
    return super.streamAll(
      searchQuery: searchQuery,
      secondLineField: secondLineField,
      where: where,
      orderBy:
          orderBy ?? Stream.value([OrderBy(field: StudyYearFields().order)]),
    );
  }

  Future<StudyYear?> getStudyYearName(int order) {
    return graphQLClient.queryAndReturnParsedNullable(
      QueryOptions(
        document: documentNodeQuerygetStudyYearName,
        operationName: 'getStudyYearName',
        variables: Variables_Query_getStudyYearName(order: order).toJson(),
        parserFn: (data) => db.parser.parseSingle(data, StudyYear.fromJson),
      ),
    );
  }
}
