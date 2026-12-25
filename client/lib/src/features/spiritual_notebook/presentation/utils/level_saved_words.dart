import 'package:church_admin/church_admin.dart';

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
