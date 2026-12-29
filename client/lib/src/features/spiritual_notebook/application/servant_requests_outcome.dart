import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:equatable/equatable.dart';

/// What a finished action did.
sealed class ServantRequestsOutcome extends Equatable {
  const ServantRequestsOutcome();
}

final class LinkRequestApproved extends ServantRequestsOutcome {
  final String typedName;

  @override
  List<Object?> get props => [typedName];

  const LinkRequestApproved(this.typedName);
}

final class LinkRequestRejected extends ServantRequestsOutcome {
  final String typedName;

  @override
  List<Object?> get props => [typedName];

  const LinkRequestRejected(this.typedName);
}

/// «تمام، سيبه»: a person who joined from the class link stays in it.
final class JoinedByLinkKept extends ServantRequestsOutcome {
  final String typedName;

  @override
  List<Object?> get props => [typedName];

  const JoinedByLinkKept(this.typedName);
}

/// «شيله من الفصل»: a person who joined from the class link is out of it.
final class JoinedByLinkRemoved extends ServantRequestsOutcome {
  final String typedName;

  @override
  List<Object?> get props => [typedName];

  const JoinedByLinkRemoved(this.typedName);
}

final class LinkRequestsApprovedAll extends ServantRequestsOutcome {
  final int count;

  @override
  List<Object?> get props => [count];

  const LinkRequestsApprovedAll(this.count);
}

final class EditRequestApproved extends ServantRequestsOutcome {
  final String displayName;

  /// The change reaches the person's record only once Church Admin's backend
  /// applies it ([EditRequest.waitsForChurchAdmin]).
  final bool waitsForChurchAdmin;

  @override
  List<Object?> get props => [displayName, waitsForChurchAdmin];

  const EditRequestApproved(
    this.displayName, {
    this.waitsForChurchAdmin = false,
  });
}

final class EditRequestRejected extends ServantRequestsOutcome {
  final String displayName;

  @override
  List<Object?> get props => [displayName];

  const EditRequestRejected(this.displayName);
}
