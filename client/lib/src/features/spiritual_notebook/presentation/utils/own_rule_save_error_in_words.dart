import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_refusal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/verses_refusal_in_words.dart';

/// Why the servant's own items were not saved.
extension OwnRuleSaveErrorInWords on OwnRuleNotSaved {
  String get inWords => switch (this) {
    OwnRuleSaveUnconfirmed() => t.notebookRules.ownItems.saveUnconfirmed,
    OwnRuleSaveWithdrawn() => t.notebookRules.ownItems.saveWithdrawn,
    OwnRuleNotChecked(:final error) => t.notebookRules.ownItems.ruleNotChecked(
      reason: error.userMessage,
    ),
    OwnRuleChangedElsewhere() => t.notebookRules.ownItems.changedElsewhere,
    OwnRuleSaveFailed(
      error: final CoreValidationException error,
    ) =>
      VersesRefusal.firstIn(error.fields)
              ?.inWords(draft, where: t.notebookRules.saveFailed.withYou) ??
          '${error.userMessage}\n${error.message}',
    OwnRuleSaveFailed(:final error) => error.userMessage,
  };
}
