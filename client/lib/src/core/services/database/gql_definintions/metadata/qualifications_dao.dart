import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/qualifications/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/qualifications/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/qualification.dart';

class QualificationsDAO extends DAOBase<Qualification>
    with StreamableDAO<Qualification>, CreatableDAO<Qualification> {
  @override
  StreamAllConfig<Qualification> get baseStreamAllConfig =>
      const StreamAllConfig(
        document: documentNodeSubscriptionwatchAllQualifications,
      );
  @override
  StreamSingleByIdConfig<Qualification> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Qualification> get baseCreateObjectConfig =>
      CreateObjectConfig(
        document: documentNodeMutationcreateQualification,
        varsConstructor: _createQualificationVarsConstructor,
        parserFn: (data) => db.parser.parseSingle(data, fromJson),
      );

  QualificationsDAO({
    required super.db,
  }) : super(fromJson: Qualification.fromJson);

  Json _createQualificationVarsConstructor({
    required Qualification newObject,
  }) => {
    'object': {'name': newObject.name},
  };
}
