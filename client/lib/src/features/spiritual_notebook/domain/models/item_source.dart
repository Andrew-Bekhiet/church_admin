import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// Where one item of a rule or a day comes from (`source`), or where a
/// person's full rule comes from (`full_rule_source`).
class ItemSource extends Equatable {
  static const String _classWord = 'فصل';

  final RuleSource kind;

  /// The class or service whose rule it is, when [kind] is
  /// [RuleSource.cohort].
  final String? cohortId;
  final String? cohortName;
  final String? ruleId;
  final String? setByName;

  /// «حطّه <الاسم>», when the Core names who set it.
  String? get setByInWords => switch (setByName) {
    final name? when name.isNotEmpty => 'حطّه $name',
    _ => null,
  };

  /// What a notebook item says beside it: who set it («من أبونا»), else
  /// where it comes from.
  String get briefInWords => switch (setByName) {
    final name? when name.isNotEmpty => 'من $name',
    _ => origin(),
  };

  @override
  List<Object?> get props => [kind, cohortId, cohortName, ruleId, setByName];

  const ItemSource({
    required this.kind,
    this.cohortId,
    this.cohortName,
    this.ruleId,
    this.setByName,
  });

  factory ItemSource.fromJson(Map<String, dynamic> json) => ItemSource(
    kind:
        RuleSource.values.firstWhereOrNull((v) => v.wireName == json['kind']) ??
        RuleSource.program,
    cohortId: json['cohort_id']?.toString(),
    cohortName: json['cohort_name']?.toString(),
    ruleId: json['rule_id']?.toString(),
    setByName: json['set_by_name']?.toString(),
  );

  /// Where it comes from: «من قانون فصل رابعة», «من قانون خدمة ثانوي», or
  /// «من قانون ثانوي» when [known], the cohorts the app holds, do not say
  /// whether it is a class or a service.
  String origin({Iterable<CoreCohort> known = const []}) {
    final name = cohortName ?? '';
    if (kind != RuleSource.cohort || name.isEmpty) return kind.label;
    final cohortKind = known.firstWhereOrNull((c) => c.id == cohortId)?.kind;

    return switch (cohortKind) {
      CoreCohortKind.classCohort when !name.startsWith(_classWord) =>
        'من قانون $_classWord $name',
      CoreCohortKind.service ||
      CoreCohortKind.servants => 'من قانون خدمة $name',
      _ => 'من قانون $name',
    };
  }

  /// Where it comes from and, when the Core names him, who set it. A comma
  /// parts them: a «·» next to a digit of a name reads as «٠».
  String inWords({Iterable<CoreCohort> known = const []}) => [
    origin(known: known),
    ?setByInWords,
  ].join('، ');
}
