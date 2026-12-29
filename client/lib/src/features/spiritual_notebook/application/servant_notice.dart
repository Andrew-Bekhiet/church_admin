import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';

/// Something the servant is told once, as a SnackBar; the screen words it.
///
/// Two notices are never equal, even with the same content, so a failure
/// that happens twice in a row is shown twice.
sealed class ServantNotice {}

/// An action the servant took failed; [error] says why.
final class ServantActionFailed extends ServantNotice {
  final CoreApiException error;

  ServantActionFailed(this.error);
}

/// Marks kept offline that the Core refused for good, so they were dropped.
final class QueuedMarksRefused extends ServantNotice {
  final int count;

  QueuedMarksRefused(this.count);
}

/// A mark made the streak reach a milestone: celebrate it.
final class StreakMilestoneReached extends ServantNotice {
  final int days;

  StreakMilestoneReached(this.days);
}

final class SacramentRecorded extends ServantNotice {
  final SacramentKind kind;

  SacramentRecorded(this.kind);
}
