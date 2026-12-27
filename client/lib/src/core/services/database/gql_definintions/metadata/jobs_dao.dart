import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/jobs/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/jobs/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/job.dart';

class JobsDAO extends DAOBase<Job> with StreamableDAO<Job>, CreatableDAO<Job> {
  @override
  StreamAllConfig<Job> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllJobs,
  );
  @override
  StreamSingleByIdConfig<Job> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Job> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateJob,
    varsConstructor: _createJobVarsConstructor,
    parserFn: (data) => db.parser.parseSingle(data, fromJson),
  );

  JobsDAO({
    required super.db,
  }) : super(fromJson: Job.fromJson);

  Json _createJobVarsConstructor({required Job newObject}) => {
    'object': {'name': newObject.name},
  };
}
