import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_skip_reason.dart';
import 'package:equatable/equatable.dart';

/// What the last write or refresh of a member's page ended in.
sealed class ServantMemberOutcome extends Equatable {
  @override
  List<Object?> get props => [];

  const ServantMemberOutcome();
}

final class EncouragementSent extends ServantMemberOutcome {
  const EncouragementSent();
}

/// The Core took the encouragement but did not send it.
final class EncouragementSkipped extends ServantMemberOutcome {
  final EncouragementSkipReason? reason;

  @override
  List<Object?> get props => [reason];

  const EncouragementSkipped(this.reason);
}

final class EncouragementFailed extends ServantMemberOutcome {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const EncouragementFailed(this.error);
}

final class LevelSaved extends ServantMemberOutcome {
  /// The day the level counts from (`YYYY-MM-DD`).
  final String levelSince;

  @override
  List<Object?> get props => [levelSince];

  const LevelSaved(this.levelSince);
}

final class LevelSaveFailed extends ServantMemberOutcome {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const LevelSaveFailed(this.error);
}

/// Why the page shown could not be read again.
final class RefreshFailed extends ServantMemberOutcome {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const RefreshFailed(this.error);
}
