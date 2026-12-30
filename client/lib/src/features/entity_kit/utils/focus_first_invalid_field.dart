import 'package:advanced_forms/advanced_forms.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

extension FocusFirstInvalidField on AdvancedFormController {
  static const double _alignment = 0.5;

  int countInvalidFieldsAndFocusFirstIfAny() {
    final invalidFields = value.allFields
        .where((field) => field.value.isInvalid)
        .toList();
    if (invalidFields.firstOrNull case final field?) {
      field.focus();
      if (field.focusNode.context case final context?) {
        Scrollable.ensureVisible(context, alignment: _alignment);
      }
    }

    return invalidFields.length;
  }
}
