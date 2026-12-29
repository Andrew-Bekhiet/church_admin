import 'package:church_admin/src/core/l10n/strings.g.dart';

enum FingerprintEmployeeCodeError {
  blank,
  alreadyLinked,
  changeNotSaved;

  static String messageOf(FingerprintEmployeeCodeError error) => error.message;

  String get message => t.fingerprintAttendance.employeeCodeError(error: this);
}
