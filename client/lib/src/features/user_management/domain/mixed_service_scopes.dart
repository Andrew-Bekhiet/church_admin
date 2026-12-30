import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:collection/collection.dart';

extension MixedServiceScopes on Iterable<AdminOnData> {
  List<Service> get servicesCoveredAsWholeAndByStudyYear => [
    for (final scopes in where(
      (scope) => scope.service != null,
    ).groupListsBy((scope) => scope.service?.id).values)
      if (scopes.any((scope) => scope.serviceStudyYearData == null) &&
          scopes.any((scope) => scope.serviceStudyYearData != null))
        ?scopes.first.service,
  ];
}
