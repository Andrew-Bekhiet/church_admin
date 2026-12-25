import 'package:church_admin/church_admin.dart';

extension ServantMemberOutcomeWords on ServantMemberState {
  String? get outcomeInWords => switch (this) {
    ServantMemberEncouragementSkipped(reason: 'not_linked') =>
      'لسه مفعّلش الأبلكيشن، التشجيع ما اتبعتش',
    ServantMemberEncouragementSkipped() => 'تعذر إرسال التشجيع',
    ServantMemberEncourageFailed(error: CoreRateLimitedException()) =>
      'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)',
    ServantMemberEncourageFailed(:final error) => error.userMessage,
    ServantMemberLevelSaved(:final levelSince) => levelSince.levelSavedInWords,
    ServantMemberLevelSaveFailed(:final error) => error.levelSaveInWords,
    _ => null,
  };
}
