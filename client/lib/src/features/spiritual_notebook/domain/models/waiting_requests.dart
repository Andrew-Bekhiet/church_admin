import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:equatable/equatable.dart';

/// The join and edit requests waiting in a servant's classes, each once
/// with the class it waits in.
class WaitingRequests extends Equatable {
  final List<CohortRequest<LinkRequest>> linkRequests;
  final List<CohortRequest<EditRequest>> editRequests;

  /// What the bell counts.
  int get count => linkRequests.length + editRequests.length;

  @override
  List<Object?> get props => [linkRequests, editRequests];

  const WaitingRequests({
    required this.linkRequests,
    required this.editRequests,
  });
}
