import 'package:church_admin/src/core/l10n/strings.g.dart';

enum ObjectEditError {
  nameRequired,
  areaRequired,
  familyIsItsOwnParent,
  familyIsItsOwnChild,
  familyOrLocationRequired,
  serviceRequired,
  studyYearsRequired,
  studyYearsReversed,
  defaultMeetingNameRequired,
  studyYearsOutsideService;

  static String messageOf(ObjectEditError error) => error.message;

  String get message => t.entityKit.editError(error: this);
}
