import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_source.freezed.dart';
part 'item_source.g.dart';

/// Where one item of a rule or a day comes from (`source`), or where a
/// person's full rule comes from (`full_rule_source`).
@coreModel
@coreFromJson
class ItemSource with _$ItemSource {
  /// A source this version does not know is the program's.
  @JsonKey(
    defaultValue: RuleSource.program,
    unknownEnumValue: RuleSource.program,
  )
  final RuleSource kind;

  /// The class or service whose rule it is, when [kind] is
  /// [RuleSource.cohort].
  final String? cohortId;

  final String? cohortName;

  final String? ruleId;

  final String? setByName;

  /// «حطّه <الاسم>», when the Core names who set it.
  String? get setByInWords => switch (setByName) {
    final name? when name.isNotEmpty => t.notebookRules.origin.setBy(
      name: name,
    ),
    _ => null,
  };

  String? get _fromSetterInWords => switch (setByName) {
    final name? when name.isNotEmpty => t.notebookRules.origin.from(from: name),
    _ => null,
  };

  /// What a notebook item says beside it: who set it («من أبونا»), else
  /// where it comes from.
  String get briefInWords => _fromSetterInWords ?? origin();

  const ItemSource({
    required this.kind,
    this.cohortId,
    this.cohortName,
    this.ruleId,
    this.setByName,
  });

  factory ItemSource.fromJson(Json json) => _$ItemSourceFromJson(json);

  /// Where it comes from: «من قانون فصل رابعة», «من قانون خدمة ثانوي», or
  /// «من قانون ثانوي» when [known], the cohorts the app holds, do not say
  /// whether it is a class or a service.
  String origin({Iterable<CoreCohort> known = const []}) =>
      switch (ruleName(known: known)) {
        final rule? when (cohortName ?? '').isNotEmpty =>
          t.notebookRules.origin.from(from: rule),
        _ => kind.label,
      };

  /// [origin] as short as a tag takes it: a class or a service is not named
  /// where its kind is known. None for his own rule when nobody is named.
  /// [toItsWriter] when the reader is the one whose rule it is.
  String? tagInWords({
    Iterable<CoreCohort> known = const [],
    bool toItsWriter = false,
  }) => switch (kind) {
    RuleSource.program => t.notebookRules.sourceTag.program,

    RuleSource.own => toItsWriter ? kind.labelToItsWriter : kind.label,

    RuleSource.personal => _fromSetterInWords,

    RuleSource.cohort => switch (_cohortKindIn(known)?.rulesLabel) {
      final label? => t.notebookRules.origin.from(from: label),
      null => origin(known: known),
    },
  };

  /// The class's or service's rule it names: «قانون فصل رابعة», «قانون خدمة
  /// ثانوي», or «قانون ثانوي» when [known] do not say which it is. A name
  /// that already starts with «فصل» or «خدمة» does not say it twice; with no
  /// name it is «القانون الجماعي». None for the program's or his own.
  String? ruleName({Iterable<CoreCohort> known = const []}) {
    final name = cohortName ?? '';
    if (kind != RuleSource.cohort) return null;
    if (name.isEmpty) return t.notebookRules.ruleName.unnamed;
    final namedKind = switch (_cohortKindIn(known)) {
      CoreCohortKind.classCohort => CoreCohortKind.classCohort,
      CoreCohortKind.service ||
      CoreCohortKind.servants => CoreCohortKind.service,
      _ => null,
    };

    return t.notebookRules.ruleName.named(name: namedKind?.named(name) ?? name);
  }

  CoreCohortKind? _cohortKindIn(Iterable<CoreCohort> known) =>
      known.firstWhereOrNull((cohort) => cohort.id == cohortId)?.kind;

  /// What this rule did to an item's target, raising it to [target]
  /// («زوّده قانون فصل رابعة لـ ٩»); none when it is not a class's or
  /// service's rule. [known] are the cohorts the app holds.
  String? raisedToInWords(
    int target, {
    Iterable<CoreCohort> known = const [],
  }) => switch (ruleName(known: known)) {
    final rule? => t.notebookRules.origin.raised(rule: rule, target: target),
    null => null,
  };

  /// Where it comes from and, when the Core names him, who set it. A comma
  /// parts them: a «·» next to a digit of a name reads as «٠».
  String inWords({Iterable<CoreCohort> known = const []}) => [
    origin(known: known),
    ?setByInWords,
  ].join(t.notebook.listSeparator);
}
