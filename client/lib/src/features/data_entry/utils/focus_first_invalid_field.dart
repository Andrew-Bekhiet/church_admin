import 'package:advanced_forms/advanced_forms.dart';
import 'package:collection/collection.dart';

extension FocusFirstInvalidField on AdvancedFormController {
  int countInvalidFieldsAndFocusFirstIfAny() {
    final invalidFields = value.allFields
        .where((field) => field.value.isInvalid)
        .toList();
    invalidFields.firstOrNull?.focus();

    return invalidFields.length;
  }
}
