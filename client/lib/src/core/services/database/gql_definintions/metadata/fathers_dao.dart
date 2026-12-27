import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/fathers/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/fathers/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/father.dart';

class FathersDAO extends DAOBase<Father>
    with StreamableDAO<Father>, CreatableDAO<Father> {
  @override
  StreamAllConfig<Father> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllFathers,
  );

  @override
  StreamSingleByIdConfig<Father> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Father> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateFather,
    varsConstructor: _createFatherVarsConstructor,
    parserFn: (data) => db.parser.parseSingle(data, fromJson),
  );

  FathersDAO({
    required super.db,
  }) : super(fromJson: Father.fromJson);

  Json _createFatherVarsConstructor({required Father newObject}) => {
    'object': {'name': newObject.name},
  };

  @override
  PaginatableStreamBase<Father> streamAll({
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
              Filter(FatherFields().isHidden, BooleanOperator.is$, false),
            ],
          ),
      orderBy:
          orderBy ??
          Stream.value(
            [
              OrderBy(field: FatherFields().name),
            ],
          ),
    );
  }
}
