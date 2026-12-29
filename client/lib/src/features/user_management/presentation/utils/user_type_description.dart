import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';

extension UserTypeDescription on UserType {
  String? automatedAccountDescriptionIn(Translations texts) {
    final descriptions = texts.userManagement.userType;

    return switch (this) {
      UserType.human => null,
      UserType.fingerprintBot => descriptions.fingerprintBot,
      UserType.maintenanceBot => descriptions.maintenanceBot,
      UserType.unknownNonHuman => descriptions.unknownNonHuman,
    };
  }
}
