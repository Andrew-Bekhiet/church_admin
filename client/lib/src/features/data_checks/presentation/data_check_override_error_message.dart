import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_error.dart';

extension DataCheckOverrideErrorMessage on DataCheckOverrideError {
  String get message => switch (this) {
    DataCheckOverrideError.notPermitted =>
      t.dataChecks.overrideErrors.notPermitted,
    DataCheckOverrideError.saveFailed => t.dataChecks.overrideErrors.saveFailed,
  };
}
