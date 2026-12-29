import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/hobbies/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/hobbies/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';

class HobbiesDAO extends DAOBase<Hobby>
    with StreamableDAO<Hobby>, CreatableDAO<Hobby> {
  @override
  StreamAllConfig<Hobby> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllHobbies,
  );
  @override
  StreamSingleByIdConfig<Hobby> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Hobby> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateHobby,
    varsConstructor: _createHobbyVarsConstructor,
    parserFn: (data) =>
        db.parser.parseSingle(data, fromJson, 'insertHobbiesOne'),
  );

  HobbiesDAO({
    required super.db,
  }) : super(fromJson: Hobby.fromJson);

  Json _createHobbyVarsConstructor({required Hobby newObject}) => {
    'object': {'name': newObject.name},
  };
}
