import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/subscriptions.gql.dart';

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
