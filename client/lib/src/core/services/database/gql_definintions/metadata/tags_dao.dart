import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/tags/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/tags/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';

class TagsDAO extends DAOBase<Tag> with StreamableDAO<Tag>, CreatableDAO<Tag> {
  @override
  StreamAllConfig<Tag> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllTags,
  );
  @override
  StreamSingleByIdConfig<Tag> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  @override
  CreateObjectConfig<Tag> get baseCreateObjectConfig => CreateObjectConfig(
    document: documentNodeMutationcreateTag,
    varsConstructor: _createTagVarsConstructor,
    parserFn: (data) => db.parser.parseSingle(data, fromJson, 'insertTagsOne'),
  );

  TagsDAO({
    required super.db,
  }) : super(fromJson: Tag.fromJson);

  Json _createTagVarsConstructor({required Tag newObject}) => {
    'object': {'name': newObject.name},
  };
}
