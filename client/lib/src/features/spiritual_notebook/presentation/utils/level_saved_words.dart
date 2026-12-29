import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';

extension LevelSavedWords on String {
  /// Says a level was saved; this is the first day of the new one.
  String get levelSavedFromDayInWords =>
      t.notebookRules.memberRule.levelSaved(date: leftToRightDate);
}

extension RuleOrLevelSaveErrorWords on CoreApiException {
  String get ruleOrLevelSaveErrorInWords => this is CoreForbiddenException
      ? t.notebookRules.memberRule.forbidden
      : userMessage;
}
