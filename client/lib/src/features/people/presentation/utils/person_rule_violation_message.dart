import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation.dart';

extension PersonRuleViolationMessage on PersonRuleViolation {
  String messageIn(Translations texts) {
    final messages = texts.people.ruleViolations;

    return switch (this) {
      AddressChangeBlockedByMove() => messages.addressChangeBlockedByMove,
      NothingPlacesThePerson() => messages.nothingPlacesThePerson,
      NoServiceOrGroupToKeepPersonEditable() =>
        messages.noServiceOrGroupToKeepPersonEditable,
      ServicesOutsideStudyYear() => messages.servicesOutsideStudyYear,
    };
  }
}
