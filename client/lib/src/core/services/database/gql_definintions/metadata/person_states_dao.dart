import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/person_states/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_state.dart';

class PersonStatesDAO extends DAOBase<PersonState>
    with StreamableDAO<PersonState> {
  @override
  StreamAllConfig<PersonState> get baseStreamAllConfig => const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllPersonStates,
  );

  @override
  StreamSingleByIdConfig<PersonState> get baseStreamSingleByIdConfig =>
      throw UnimplementedError();

  PersonStatesDAO({
    required super.db,
  }) : super(fromJson: PersonState.fromJson);
}
