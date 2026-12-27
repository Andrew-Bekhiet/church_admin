import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';

extension ServantNoticeMessage on ServantNotice {
  String get message => switch (this) {
    ServantActionFailed(:final error) => error.userMessage,
    QueuedMarksRefused(count: 1) => t.notebookDay.notice.markRefused,
    QueuedMarksRefused(:final count) => t.notebookDay.notice.marksRefused(
      count: count.inArabicDigits,
    ),
    StreakMilestoneReached(:final days) => t.notebookDay.notice.streakMilestone(
      days: days.inArabicDigits,
    ),
    SacramentRecorded(:final kind) => t.notebookDay.notice.sacramentRecorded(
      kind: kind,
    ),
  };
}
