import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_rule.freezed.dart';
part 'group_rule.g.dart';

/// A rule a servant set for his whole class, or the priest for a whole
/// service (`GET /v1/cohorts/{id}/rules`).
@coreModel
@coreFromJson
class GroupRule with _$GroupRule {
  // The audiences at [key], skipping any this version does not know.
  static Object? _knownAudiences(Map<dynamic, dynamic> json, String key) =>
      CoreJson.list(json, key)
          ?.where((raw) => GroupAudience.values.any((v) => v.wireName == raw))
          .toList();

  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: '')
  final String cohortId;

  @JsonKey(defaultValue: '')
  final String cohortName;

  @JsonKey(readValue: _knownAudiences, defaultValue: <GroupAudience>[])
  final List<GroupAudience> audiences;

  /// A kind this version does not know adds its items.
  @JsonKey(defaultValue: GroupRuleMode.add, unknownEnumValue: GroupRuleMode.add)
  final GroupRuleMode mode;

  @JsonKey(defaultValue: '')
  final String startsOn;

  /// The rule's last day; none while it is open.
  final String? endsOn;

  /// Whether the caller may edit or end it; a rule of the service above a
  /// class is read-only there.
  @JsonKey(defaultValue: false)
  final bool canEdit;

  final String? setByName;

  /// How many people it reaches today.
  @JsonKey(defaultValue: 0)
  final int reaches;

  @JsonKey(readValue: CoreJson.object)
  final GroupRuleVersion current;

  /// The version that takes over on a later day, if one was saved.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final GroupRuleVersion? next;

  /// The version an edit opens on: the coming one, else the running one.
  GroupRuleVersion get latestVersion => next ?? current;

  /// The kind of [latestVersion]: its own, else the rule's.
  GroupRuleMode get latestMode => latestVersion.mode ?? mode;

  /// The kind in force today.
  GroupRuleMode get currentMode => current.mode ?? mode;

  String get title => cohortName.isEmpty
      ? t.notebookRules.groupRules.single
      : t.notebookRules.ruleName.named(name: cohortName);

  /// Its first day and, when it has one, its last («من ٢٠٢٦/١٢/١ لحد …»).
  String get datesInWords => [
    t.notebookRules.groupRuleCard.starts(start: startsOn.leftToRightDate),
    if (endsOn case final endsOn?)
      t.notebookRules.groupRuleCard.until(end: endsOn.leftToRightDate),
  ].join(' ');

  /// What its next version changes from that version's first day: its kind
  /// («من ٢٠٢٦/١٢/١١: قانون كامل»), or «بنود جديدة» when it keeps the kind;
  /// none without a next version.
  String? get nextInWords {
    final next = this.next;
    if (next == null) return null;
    final nextMode = next.mode ?? mode;

    return t.notebookRules.groupRuleCard.next(
      date: next.effectiveDate.leftToRightDate,
      change: nextMode == currentMode
          ? t.notebookRules.groupRuleCard.newItems
          : nextMode.label,
    );
  }

  const GroupRule({
    required this.id,
    required this.cohortId,
    required this.cohortName,
    required this.audiences,
    required this.mode,
    required this.startsOn,
    required this.canEdit,
    required this.reaches,
    required this.current,
    this.endsOn,
    this.setByName,
    this.next,
  });

  factory GroupRule.fromJson(Json json) => _$GroupRuleFromJson(json);

  /// Where it comes from when it is not [cohort]'s own; none for its own. A
  /// servants cohort's rules are its service's own.
  String? inheritedInWords(CoreCohort cohort) =>
      cohort.isServantsCohort || cohortId == cohort.id
      ? null
      : cohortName.isEmpty
      ? t.notebookRules.groupRuleCard.fromService
      : t.notebookRules.groupRuleCard.starts(
          start: CoreCohortKind.service.named(cohortName),
        );

  List<RuleWeekday> weekdaysOn(CairoDay day) => switch (next) {
    final next? when _hasStarted(next, on: day) => next.weekdays,
    _ => current.weekdays,
  };

  /// The week it gives on [day]; empty before it starts.
  RuleWeek weekOn(CairoDay day) => RuleWeek.of(
    statusOn(day) == GroupRuleStatus.upcoming ? const [] : weekdaysOn(day),
  );

  /// The day an edit opens on: the latest of [today], its first day and its
  /// latest version's.
  CairoDay editsStartOn(CairoDay today) => [
    today,
    ?CairoDay.tryParseWire(startsOn),
    ?CairoDay.tryParseWire(latestVersion.effectiveDate),
  ].reduce((latest, day) => day.daysSince(latest) > 0 ? day : latest);

  /// Whether it runs on [today], starts later or is over; its last day still
  /// runs.
  GroupRuleStatus statusOn(CairoDay today) {
    if (CairoDay.tryParseWire(startsOn) case final start?
        when start.daysSince(today) > 0) {
      return GroupRuleStatus.upcoming;
    }
    if (CairoDay.tryParseWire(endsOn) case final end?
        when today.daysSince(end) > 0) {
      return GroupRuleStatus.ended;
    }

    return GroupRuleStatus.active;
  }

  bool _hasStarted(GroupRuleVersion version, {required CairoDay on}) =>
      switch (CairoDay.tryParseWire(version.effectiveDate)) {
        final first? => on.daysSince(first) >= 0,
        null => false,
      };

  /// The earliest day that may be its last: [today], or its first day when
  /// that is later. None once the rule is over.
  CairoDay? earliestLastDayOn(CairoDay today) => switch (statusOn(today)) {
    GroupRuleStatus.ended => null,
    GroupRuleStatus.upcoming => CairoDay.tryParseWire(startsOn),
    GroupRuleStatus.active => today,
  };
}
