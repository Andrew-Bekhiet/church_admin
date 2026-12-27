import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation_section.dart';

sealed class PersonRuleViolation {
  String get message;

  PersonRuleViolationSection get section;

  const PersonRuleViolation();
}

final class AddressChangeBlockedByMove extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.household;

  @override
  String get message => t.people.ruleViolations.addressChangeBlockedByMove;

  const AddressChangeBlockedByMove();
}

final class NothingPlacesThePerson extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.memberships;

  @override
  String get message => t.people.ruleViolations.nothingPlacesThePerson;

  const NothingPlacesThePerson();
}

final class NoServiceOrGroupToKeepPersonEditable extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.memberships;

  @override
  String get message =>
      t.people.ruleViolations.noServiceOrGroupToKeepPersonEditable;

  const NoServiceOrGroupToKeepPersonEditable();
}

final class ServicesOutsideStudyYear extends PersonRuleViolation {
  @override
  PersonRuleViolationSection get section =>
      PersonRuleViolationSection.memberships;

  @override
  String get message => t.people.ruleViolations.servicesOutsideStudyYear;

  const ServicesOutsideStudyYear();
}
