import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation_section.dart';

sealed class PersonRuleViolation {
  PersonRuleViolationSection get section;

  const PersonRuleViolation();
}

final class AddressChangeBlockedByMove extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.household;

  const AddressChangeBlockedByMove();
}

final class NothingPlacesThePerson extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.memberships;

  const NothingPlacesThePerson();
}

final class NoServiceOrGroupToKeepPersonEditable extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.memberships;

  const NoServiceOrGroupToKeepPersonEditable();
}

final class ServicesOutsideStudyYear extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.memberships;

  const ServicesOutsideStudyYear();
}
