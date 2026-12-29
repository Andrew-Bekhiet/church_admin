import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';

extension LevelSavedWords on String {
  /// Says a level was saved; this is the first day of the new one.
  String get levelSavedFromDayInWords =>
      'تم تحديث المستوى ويبدأ من $leftToRightDate';
}

extension RuleOrLevelSaveErrorWords on CoreApiException {
  String get ruleOrLevelSaveErrorInWords => this is CoreForbiddenException
      ? 'ليست لديك صلاحية تعديل القانون والمستوى'
      : userMessage;
}
