import 'package:church_admin/church_admin.dart';

extension RuleSaveErrorInWords on CoreApiException {
  /// The Core takes no rule with a question for one whose questions are off,
  /// so a refused save that [addsQuestion] says they may be. [where] names
  /// whose they are.
  String inRuleSaveWords({
    required bool addsQuestion,
    required String where,
  }) => switch (this) {
    CoreValidationException() when addsQuestion =>
      'القانون ما اتحفظش. ممكن الأسئلة تكون مقفولة $where. '
          'شيل السؤال الجديد وتقدر تحفظ الباقي.',
    _ => userMessage,
  };
}
