import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';

/// Builds home-only filters for public container data.
///
/// Areas, streets, and services remain publicly queryable for data-entry
/// selectors. These filters restrict only the home lists to containers covered
/// by the current user's global or scoped permissions.
class HomeContainerVisibility {
  final bool hasGlobalAccess;
  final List<String> areasIds;
  final List<String> servicesIds;
  final List<String> groupsIds;

  List<Filter> get areaFilters => _fieldInFilters(AreaFields().id, areasIds);

  List<Filter> get streetFilters {
    if (hasGlobalAccess) return const [];

    if (areasIds.isEmpty) {
      return _fieldInFilters(StreetFields().id, const []);
    }

    return [
      Filter(
        StreetFields().areas.redirectTo(AreaFields().id),
        MultiSelectOperator.anyOf,
        areasIds,
      ),
    ];
  }

  List<Filter> get serviceFilters {
    if (hasGlobalAccess) return const [];

    final scopedFilters = <Filter>[
      if (servicesIds.isNotEmpty)
        Filter(
          ServiceFields().id,
          MultiSelectOperator.anyOf,
          servicesIds,
        ),
      if (groupsIds.isNotEmpty)
        Filter(
          ServiceFields().groups.redirectTo(GroupFields().id),
          MultiSelectOperator.anyOf,
          groupsIds,
        ),
    ];

    if (scopedFilters.isEmpty) {
      return _fieldInFilters(ServiceFields().id, const []);
    }

    if (scopedFilters.length == 1) return scopedFilters;

    return [
      Filter(
        const DotField(),
        LogicalOperator.or,
        scopedFilters,
      ),
    ];
  }

  const HomeContainerVisibility({
    required this.hasGlobalAccess,
    required this.areasIds,
    required this.servicesIds,
    required this.groupsIds,
  });

  factory HomeContainerVisibility.fromUser(User? user) {
    final adminOn = user?.adminOn ?? const <AdminOnData>[];

    return HomeContainerVisibility(
      hasGlobalAccess: user?.permissions.readAllData ?? false,
      areasIds: adminOn
          .map((scope) => scope.area?.id)
          .nonNulls
          .toSet()
          .toList(growable: false),
      servicesIds: adminOn
          .map((scope) => scope.service?.id)
          .nonNulls
          .toSet()
          .toList(growable: false),
      groupsIds: adminOn
          .map((scope) => scope.group?.id)
          .nonNulls
          .toSet()
          .toList(growable: false),
    );
  }

  List<Filter> _fieldInFilters(FieldMetadata field, List<String> ids) {
    if (hasGlobalAccess) return const [];

    return [
      Filter(
        field,
        MultiSelectOperator.anyOf,
        ids,
      ),
    ];
  }
}
