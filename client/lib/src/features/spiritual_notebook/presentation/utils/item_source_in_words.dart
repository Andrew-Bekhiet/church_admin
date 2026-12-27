import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:collection/collection.dart';

extension ItemSourceInWords on ItemSource {
  /// What a notebook item says beside it: who set it («من أبونا»), else
  /// where it comes from.
  String briefIn(Translations texts) => switch (setByName) {
    final name? when name.isNotEmpty => texts.notebookRules.origin.from(
      from: name,
    ),
    _ => originIn(texts),
  };

  /// «حطّه <الاسم>», when the Core names who set it.
  String? setByIn(Translations texts) => switch (setByName) {
    final name? when name.isNotEmpty => texts.notebookRules.origin.setBy(
      name: name,
    ),
    _ => null,
  };

  /// Where it comes from: «من قانون فصل رابعة», «من قانون خدمة ثانوي», or
  /// «من قانون ثانوي» when [known], the cohorts the app holds, do not say
  /// whether it is a class or a service.
  String originIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => switch (ruleNameIn(texts, known: known)) {
    final rule? when (cohortName ?? '').isNotEmpty =>
      texts.notebookRules.origin.from(from: rule),
    _ => texts.notebookRules.source(source: kind),
  };

  /// The class's or service's rule it names: «قانون فصل رابعة», «قانون خدمة
  /// ثانوي», or «قانون ثانوي» when [known] do not say which it is. A name
  /// that already starts with «فصل» or «خدمة» does not say it twice; with no
  /// name it is «القانون الجماعي». None for the program's or his own.
  String? ruleNameIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) {
    final name = cohortName ?? '';
    if (kind != RuleSource.cohort) return null;
    if (name.isEmpty) return texts.notebookRules.ruleName.unnamed;
    final word = switch (known
        .firstWhereOrNull((c) => c.id == cohortId)
        ?.kind) {
      CoreCohortKind.classCohort => texts.notebookRules.cohortWord.classCohort,
      CoreCohortKind.service ||
      CoreCohortKind.servants => texts.notebookRules.cohortWord.service,
      _ => null,
    };

    return switch (word) {
      final word? when !name.startsWith(word) =>
        texts.notebookRules.ruleName.ofCohort(cohort: word, name: name),
      _ => texts.notebookRules.ruleName.named(name: name),
    };
  }

  /// What this rule did to an item's target, raising it to [target]
  /// («زوّده قانون فصل رابعة لـ ٩»); none when it is not a class's or
  /// service's rule. [known] are the cohorts the app holds.
  String? raisedToIn(
    Translations texts, {
    required int target,
    Iterable<CoreCohort> known = const [],
  }) => switch (ruleNameIn(texts, known: known)) {
    final rule? => texts.notebookRules.origin.raised(
      rule: rule,
      target: target.inArabicDigits,
    ),
    null => null,
  };

  /// Where it comes from and, when the Core names him, who set it. A comma
  /// parts them: a «·» next to a digit of a name reads as «٠».
  String lineIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => [
    originIn(texts, known: known),
    ?setByIn(texts),
  ].join(texts.notebook.listSeparator);
}
