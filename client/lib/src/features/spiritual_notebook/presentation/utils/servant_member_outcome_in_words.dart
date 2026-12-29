import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_skip_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/level_saved_words.dart';

extension ServantMemberOutcomeInWords on ServantMemberOutcome {
  /// None for an encouragement sent: its button says so.
  String? get messageInWords => switch (this) {
    RefreshFailed() => 'تعذر تحميل بيانات المخدوم',
    EncouragementSkipped(reason: EncouragementSkipReason.notLinked) =>
      'لسه مفعّلش الأبلكيشن، التشجيع ما اتبعتش',
    EncouragementSkipped() => 'تعذر إرسال التشجيع',
    EncouragementFailed(error: CoreRateLimitedException()) =>
      'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)',
    EncouragementFailed(:final error) => error.userMessage,
    LevelSaved(:final levelSince) => levelSince.levelSavedFromDayInWords,
    LevelSaveFailed(:final error) => error.ruleOrLevelSaveErrorInWords,
    EncouragementSent() => null,
  };
}
