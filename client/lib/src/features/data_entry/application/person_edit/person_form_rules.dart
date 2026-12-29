import 'package:church_admin/src/features/data_entry/application/person_edit/person_household_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_memberships_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_work_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/domain/out_of_sight_after_save.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_rule_violation.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';

/// The rules that tie several sections of a person's form together.
final class PersonFormRules {
  final PersonHouseholdFormController _household;
  final PersonMembershipsFormController _memberships;
  final PersonWorkFormController _work;
  final User? _currentUser;
  final OutOfSightAfterSave _outOfSight;

  bool get _nothingPlacesThePerson =>
      _household.hasNoAddress &&
      _household.family.fieldValue == null &&
      _memberships.memberships.fieldValue.servicesAndGroups.isEmpty;

  bool get _servicesAreOutsideStudyYear => switch (_work.studyYear.fieldValue) {
    StudyYear(:final order) when _work.isStudent =>
      _memberships.memberships.fieldValue.services.any(
        (service) => service.isOutsideStudyYearRangeOf(order),
      ),
    _ => false,
  };

  bool get _noServiceOrGroupKeepsPersonEditable {
    final family = _household.family.fieldValue;
    final address = _household.editedAddress;
    final area = address?.area;
    final canEditFamily = family == null || _currentUserCanEdit(family);
    final canEditAddress =
        area == null || address?.street == null || _currentUserCanEdit(area);

    return !canEditFamily &&
        !canEditAddress &&
        _memberships.memberships.fieldValue.servicesAndGroups.isEmpty;
  }

  const PersonFormRules({
    required this._household,
    required this._memberships,
    required this._work,
    required this._currentUser,
    required this._outOfSight,
  });

  /// [readEdited] is asked only when the address of [saved] was changed.
  Set<PersonRuleViolation> violations({
    required Person? saved,
    required Person Function() readEdited,
  }) => {
    if (_nothingPlacesThePerson) const NothingPlacesThePerson(),
    if (_addressChangeIsBlockedByMove(saved: saved, readEdited: readEdited))
      const AddressChangeBlockedByMove(),
    if (_servicesAreOutsideStudyYear) const ServicesOutsideStudyYear(),
    if (_noServiceOrGroupKeepsPersonEditable)
      const NoServiceOrGroupToKeepPersonEditable(),
  };

  bool _addressChangeIsBlockedByMove({
    required Person? saved,
    required Person Function() readEdited,
  }) {
    if (saved == null) return false;

    final addressWasChangedInPlace =
        _household.family.fieldValue?.id == saved.family?.id &&
        _household.editedAddress != saved.address;

    return addressWasChangedInPlace &&
        _outOfSight.isMovedOutOfSightIgnoringAddress(saved, readEdited());
  }

  bool _currentUserCanEdit(ViewableWithID object) =>
      _currentUser?.canEditObject(object) ?? false;
}
