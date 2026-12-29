import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/shammas_levels/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/shammas_level.dart';

class ShammasLevelsDAO extends DAOBase<ShammasLevel>
    with StreamableDAO<ShammasLevel> {
  @override
  StreamAllConfig<ShammasLevel> get baseStreamAllConfig =>
      const StreamAllConfig(
        document: documentNodeSubscriptionwatchAllShammasLevels,
      );

  @override
  StreamSingleByIdConfig<ShammasLevel> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  ShammasLevelsDAO({
    required super.db,
  }) : super(fromJson: ShammasLevel.fromJson);
}
