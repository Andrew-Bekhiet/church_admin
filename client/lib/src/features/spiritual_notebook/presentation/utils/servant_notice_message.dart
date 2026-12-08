import 'package:church_admin/church_admin.dart';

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
