import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';

extension EnabledFilters on Iterable<Filter> {
  List<Filter> whereEnabled() {
    final enabled = <Filter>[];
    for (final filter in this) {
      if (!filter.field.isEnabled) {
        continue;
      }
      if ((filter.operator, filter.value) case (
        LogicalOperator(),
        final List<Filter> children,
      )) {
        final enabledChildren = children.whereEnabled();
        if (enabledChildren.isEmpty) {
          continue;
        }
        enabled.add(filter.copyWith(value: enabledChildren));
        continue;
      }
      enabled.add(filter);
    }

    return enabled;
  }
}
