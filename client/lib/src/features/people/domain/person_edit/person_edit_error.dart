import 'package:church_admin/src/core/l10n/strings.g.dart';

enum PersonEditError {
  nameRequired,
  invalidNationalId,
  familyRequired,
  familyOrAddressRequired,
  shammasLevelRequired,
  cannotRemoveServicesOrGroups;

  static String messageOf(PersonEditError error) => error.message;

  String get message => t.people.editError(error: this);
}
