import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/person_types/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/person_types/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/person_types/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:graphql/client.dart';

class PersonTypesDAO extends DAOBase<PersonType>
    with StreamableDAO<PersonType>, CreatableDAO<PersonType> {
  @override
  StreamAllConfig<PersonType> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllPersonTypes,
  );

  @override
  StreamSingleByIdConfig<PersonType> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<PersonType> get baseCreateObjectConfig =>
      CreateObjectConfig(
        document: documentNodeMutationcreatePersonType,
        varsConstructor: _createPersonTypeVarsConstructor,
        parserFn: (data) =>
            db.parser.parseSingle(data, fromJson, 'insertPersonTypesOne'),
      );

  PersonTypesDAO({
    required super.db,
  }) : super(fromJson: PersonType.fromJson);

  @override
  PaginatableStreamBase<PersonType> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) {
    return super.streamAll(
      searchQuery: searchQuery,
      secondLineField: secondLineField,
      where:
          where ??
          Stream.value(
            [
              Filter(PersonTypeFields().isHidden, BooleanOperator.is$, false),
            ],
          ),
      orderBy:
          orderBy ??
          Stream.value(
            [
              OrderBy(
                field: PersonTypeFields().isFamilyAdmin,
                value: OrderByValue.desc,
              ),
              OrderBy(field: PersonTypeFields().order),
              OrderBy(field: PersonTypeFields().isHidden),
            ],
          ),
    );
  }

  Future<List<PersonType>> fetchFamilyRoles() {
    return graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQueryfamilyRoles,
        operationName: 'familyRoles',
        parserFn: (data) => (data['personTypes'] as List)
            .map((role) => PersonType.fromJson(Json.from(role as Map)))
            .toList(),
      ),
    );
  }

  Json _createPersonTypeVarsConstructor({required PersonType newObject}) => {
    'object': {'name': newObject.name},
  };
}
