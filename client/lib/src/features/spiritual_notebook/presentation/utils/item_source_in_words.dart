import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_cohort_kind_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_source_in_words.dart';

extension ItemSourceInWords on ItemSource {
  /// «حطّه <الاسم>», when the Core names who set it.
  String? setByIn(Translations texts) => switch (setByName) {
    final name? when name.isNotEmpty => texts.notebookRules.origin.setBy(
      name: name,
    ),
    _ => null,
  };

  String? _fromSetterIn(Translations texts) => switch (setByName) {
    final name? when name.isNotEmpty => texts.notebookRules.origin.from(
      from: name,
    ),
    _ => null,
  };

  /// What a notebook item says beside it: who set it («من أبونا»), else
  /// where it comes from.
  String briefIn(Translations texts) => _fromSetterIn(texts) ?? originIn(texts);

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

  /// [originIn] as short as a tag takes it: a class or a service is not named
  /// where its kind is known. None for his own rule when nobody is named.
  /// [toItsWriter] when the reader is the one whose rule it is.
  String? tagIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
    bool toItsWriter = false,
  }) => switch (kind) {
    RuleSource.program => texts.notebookRules.sourceTag.program,

    RuleSource.own =>
      toItsWriter
          ? kind.labelToItsWriterIn(texts)
          : texts.notebookRules.source(source: kind),

    RuleSource.personal => _fromSetterIn(texts),

    RuleSource.cohort => switch (cohortKindIn(known)?.rulesLabelIn(texts)) {
      final label? => texts.notebookRules.origin.from(from: label),
      null => originIn(texts, known: known),
    },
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
    final namedKind = switch (cohortKindIn(known)) {
      CoreCohortKind.classCohort => CoreCohortKind.classCohort,
      CoreCohortKind.service ||
      CoreCohortKind.servants => CoreCohortKind.service,
      _ => null,
    };

    return texts.notebookRules.ruleName.named(
      name: namedKind?.namedIn(texts, name) ?? name,
    );
  }

  /// What this rule did to an item's target, raising it to [target]
  /// («زوّده قانون فصل رابعة لـ ٩»); none when it is not a class's or
  /// service's rule. [known] are the cohorts the app holds.
  String? raisedToIn(
    Translations texts,
    int target, {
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
  String lineIn(Translations texts, {Iterable<CoreCohort> known = const []}) =>
      [
        originIn(texts, known: known),
        ?setByIn(texts),
      ].join(texts.notebook.listSeparator);
}
