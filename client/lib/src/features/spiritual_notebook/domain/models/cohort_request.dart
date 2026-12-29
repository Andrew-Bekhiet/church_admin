import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:equatable/equatable.dart';

/// A join or edit request with the class it waits in, for a list that
/// gathers all the servant's classes.
class CohortRequest<T> extends Equatable {
  final CoreCohort cohort;
  final T request;

  @override
  List<Object?> get props => [cohort, request];

  const CohortRequest({required this.cohort, required this.request});
}
