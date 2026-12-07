import 'package:church_admin/church_admin.dart';

/// Something the servant is told once, as a SnackBar.
///
/// Two notices are never equal, even with the same text, so a failure that
/// happens twice in a row is shown twice.
sealed class ServantNotice {
  String get message;
}

/// An action the servant took failed; [message] says why.
final class ServantActionFailed extends ServantNotice {
  @override
  final String message;

  ServantActionFailed(this.message);
}

/// Marks kept offline that the Core refused for good, so they were dropped.
final class QueuedMarksRefused extends ServantNotice {
  final int count;

  @override
  String get message => count == 1
      ? 'علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.'
      : '$count علامات كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.';

  QueuedMarksRefused(this.count);
}

/// A mark made the streak reach a milestone: celebrate it.
final class StreakMilestoneReached extends ServantNotice {
  final int days;

  @override
  String get message => 'مبروك! وصلت لسلسلة $days يوم متواصل';

  StreakMilestoneReached(this.days);
}

final class SacramentRecorded extends ServantNotice {
  final SacramentKind kind;

  @override
  String get message => kind.recordedMessage;

  SacramentRecorded(this.kind);
}
