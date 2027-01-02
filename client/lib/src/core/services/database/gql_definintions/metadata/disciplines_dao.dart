import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';

class DisciplinesDAO extends DAOBase<Discipline>
    with StreamableDAO<Discipline>, CreatableDAO<Discipline> {
  @override
  StreamAllConfig<Discipline> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllDisciplines,
  );
  @override
  StreamSingleByIdConfig<Discipline> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Discipline> get baseCreateObjectConfig =>
      CreateObjectConfig(
        document: documentNodeMutationcreateDiscipline,
        varsConstructor: _createDisciplineVarsConstructor,
        parserFn: (data) => db.parser.parseSingle(data, fromJson),
      );

  DisciplinesDAO({
    required super.db,
  }) : super(fromJson: Discipline.fromJson);

  Json _createDisciplineVarsConstructor({
    required Discipline newObject,
  }) => {
    'object': Input_DisciplinesInsertInput(
      name: newObject.name,
      qualificationId: newObject.qualification?.id.toUuid(),
      collegeId: newObject.college?.id.toUuid(),
    ).toJson(),
  };
}
