import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/churches/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/churches/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/church.dart';

class ChurchesDAO extends DAOBase<Church>
    with StreamableDAO<Church>, CreatableDAO<Church> {
  @override
  StreamAllConfig<Church> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllChurches,
  );
  @override
  StreamSingleByIdConfig<Church> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Church> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateChurch,
    varsConstructor: _createChurchVarsConstructor,
    parserFn: (data) => db.parser.parseSingle(data, fromJson),
  );

  ChurchesDAO({
    required super.db,
  }) : super(fromJson: Church.fromJson);

  Json _createChurchVarsConstructor({required Church newObject}) => {
    'object': {'name': newObject.name},
  };

  @override
  PaginatableStreamBase<Church> streamAll({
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
              Filter(ChurchFields().isHidden, BooleanOperator.is$, false),
            ],
          ),
      orderBy:
          orderBy ??
          Stream.value(
            [
              OrderBy(field: ChurchFields().name),
            ],
          ),
    );
  }
}
