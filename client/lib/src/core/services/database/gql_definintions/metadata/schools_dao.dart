import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/schools/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/schools/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/school.dart';

class SchoolsDAO extends DAOBase<School>
    with StreamableDAO<School>, CreatableDAO<School> {
  @override
  StreamAllConfig<School> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllSchools,
  );
  @override
  StreamSingleByIdConfig<School> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<School> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateSchool,
    varsConstructor: _createSchoolVarsConstructor,
    parserFn: (data) => db.parser.parseSingle(data, fromJson),
  );

  SchoolsDAO({
    required super.db,
  }) : super(fromJson: School.fromJson);

  Json _createSchoolVarsConstructor({required School newObject}) => {
    'object': {'name': newObject.name},
  };
}
