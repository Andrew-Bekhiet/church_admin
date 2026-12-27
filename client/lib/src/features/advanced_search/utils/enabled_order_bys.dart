import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';

extension EnabledOrderBys on Iterable<OrderBy> {
  List<OrderBy> whereEnabled() =>
      where((orderBy) => orderBy.field.isEnabled).toList();
}
