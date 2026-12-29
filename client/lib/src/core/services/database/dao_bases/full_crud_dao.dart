import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/deletable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/updatable_dao.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';

abstract class FullCRUDDAO<T extends ViewableWithID> extends DAOBase<T>
    with StreamableDAO<T>, CreatableDAO<T>, UpdatableDAO<T>, DeletableDAO<T> {
  FullCRUDDAO({
    required super.db,
    required super.fromJson,
  });
}
