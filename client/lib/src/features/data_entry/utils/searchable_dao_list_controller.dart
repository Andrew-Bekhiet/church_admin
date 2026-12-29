import 'package:church_admin/church_admin.dart';

abstract final class SearchableDaoListController {
  static ViewableObjectListController<T> over<T extends ViewableWithID>(
    StreamableDAO<T> dao,
    Stream<String?> search,
  ) => ViewableObjectListController<T>(
    objectsPaginatableStream: dao.streamAll(searchQuery: search),
  );
}
