import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_refusal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/verses_refusal_in_words.dart';

extension RuleSaveErrorInWords on CoreApiException {
  /// The Core takes no rule with a question for one whose questions are off,
  /// so a refused save that [addsQuestion] says they may be. [where] names
  /// whose they are.
  String inRuleSaveWords({
    required bool addsQuestion,
    required String where,
    required RuleWeek week,
  }) => switch (this) {
    CoreValidationException(:final fields) =>
      VersesRefusal.firstIn(fields)?.inWords(week, where: where) ??
          (addsQuestion
              ? t.notebookRules.saveFailed.questionsClosed(where: where)
              : userMessage),
    CoreFeatureDisabledException(isAboutVerses: true) =>
      t.notebookRules.saveFailed.versesClosed(where: where),
    _ => userMessage,
  };
}
