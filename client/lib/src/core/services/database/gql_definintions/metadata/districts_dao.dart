import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/districts/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/districts/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';

class DistrictsDAO extends DAOBase<District>
    with StreamableDAO<District>, CreatableDAO<District> {
  @override
  StreamAllConfig<District> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllDistricts,
  );

  @override
  StreamSingleByIdConfig<District> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<District> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateDistrict,
    varsConstructor: _createDistrictVarsConstructor,
    parserFn: (data) =>
        db.parser.parseSingle(data, fromJson, 'insertDistrictsOne'),
  );

  DistrictsDAO({required super.db}) : super(fromJson: District.fromJson);

  Json _createDistrictVarsConstructor({required District newObject}) => {
    'object': {'name': newObject.name},
  };
}
