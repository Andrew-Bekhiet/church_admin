import 'package:church_admin/src/features/data_checks/application/data_check_override_error.dart';

extension DataCheckOverrideErrorMessage on DataCheckOverrideError {
  String get message => switch (this) {
    DataCheckOverrideError.notPermitted =>
      'لا تملك صلاحية تعديل حالة هذه العائلة',
    DataCheckOverrideError.saveFailed => 'تعذر حفظ التعديل، حاول مرة أخرى',
  };
}
