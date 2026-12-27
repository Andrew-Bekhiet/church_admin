import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';

abstract final class SearchableDaoListController {
  static ViewableObjectListController<T> over<T extends ViewableWithID>(
    StreamableDAO<T> dao,
    Stream<String?> search,
  ) => ViewableObjectListController<T>(
    objectsPaginatableStream: dao.streamAll(searchQuery: search),
  );
}
