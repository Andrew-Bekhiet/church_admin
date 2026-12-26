import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

extension ServiceScopes on Iterable<AdminOnData> {
  /// The services covered both as a whole and by study year.
  List<Service> get servicesWithMixedScopes => [
    for (final scopes in where(
      (scope) => scope.service != null,
    ).groupListsBy((scope) => scope.service?.id).values)
      if (scopes.any((scope) => scope.serviceStudyYearData == null) &&
          scopes.any((scope) => scope.serviceStudyYearData != null))
        ?scopes.first.service,
  ];
}
