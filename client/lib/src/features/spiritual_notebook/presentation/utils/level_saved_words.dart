import 'package:church_admin/church_admin.dart';

extension LevelSavedWords on String {
  String get levelSavedInWords => 'تم تحديث المستوى ويبدأ من $leftToRightDate';
}

extension LevelSaveErrorWords on CoreApiException {
  String get levelSaveInWords => this is CoreForbiddenException
      ? 'ليست لديك صلاحية تعديل القانون والمستوى'
      : userMessage;
}
