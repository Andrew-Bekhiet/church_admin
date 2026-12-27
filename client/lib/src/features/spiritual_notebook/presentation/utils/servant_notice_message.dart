import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';

extension ServantNoticeMessage on ServantNotice {
  String get message => switch (this) {
    ServantActionFailed(:final error) => error.userMessage,
    QueuedMarksRefused(count: 1) =>
      'علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
    QueuedMarksRefused(:final count) =>
      '${count.inArabicDigits} علامات كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
    StreakMilestoneReached(:final days) =>
      'مبروك! وصلت لسلسلة ${days.inArabicDigits} يوم متواصل',
    SacramentRecorded(:final kind) => kind.recordedMessage,
  };
}
