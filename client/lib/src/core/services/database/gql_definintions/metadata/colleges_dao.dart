import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/colleges/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/colleges/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/college.dart';

class CollegesDAO extends DAOBase<College>
    with StreamableDAO<College>, CreatableDAO<College> {
  @override
  StreamAllConfig<College> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllColleges,
  );
  @override
  StreamSingleByIdConfig<College> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<College> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateCollege,
    varsConstructor: _createCollegeVarsConstructor,
    parserFn: (data) => db.parser.parseSingle(data, fromJson),
  );

  CollegesDAO({
    required super.db,
  }) : super(fromJson: College.fromJson);

  Json _createCollegeVarsConstructor({required College newObject}) => {
    'object': {'name': newObject.name},
  };
}
