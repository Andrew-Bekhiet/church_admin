import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A rule a servant set for his whole class, or the priest for a whole
/// service (`GET /v1/cohorts/{id}/rules`).
class GroupRule extends Equatable {
  final String id;
  final String cohortId;
  final String cohortName;
  final List<GroupAudience> audiences;
  final GroupRuleMode mode;
  final String startsOn;

  /// The rule's last day; none while it is open.
  final String? endsOn;

  /// Whether the caller may edit or end it; a rule of the service above a
  /// class is read-only there.
  final bool canEdit;
  final String? setByName;

  /// How many people it reaches today.
  final int reaches;
  final GroupRuleVersion current;

  /// The version that takes over on a later day, if one was saved.
  final GroupRuleVersion? next;

  /// Its first day and, when it has one, its last («من ٢٠٢٦/١٢/١ لحد …»).
  String get datesInWords => [
    'من ${startsOn.leftToRightDate}',
    if (endsOn case final endsOn?) 'لحد ${endsOn.leftToRightDate}',
  ].join(' ');

  /// What its next version changes from that version's first day: its kind
  /// («من ٢٠٢٦/١٢/١١: قانون كامل»), or «بنود جديدة» when it keeps the kind;
  /// none without a next version.
  String? get nextInWords {
    final next = this.next;
    if (next == null) return null;
    final nextMode = next.mode ?? mode;

    return 'من ${next.effectiveDate.leftToRightDate}: '
        '${nextMode == (current.mode ?? mode) ? 'بنود جديدة' : nextMode.label}';
  }

  @override
  List<Object?> get props => [
    id,
    cohortId,
    cohortName,
    audiences,
    mode,
    startsOn,
    endsOn,
    canEdit,
    setByName,
    reaches,
    current,
    next,
  ];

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

  factory GroupRule.fromJson(Map<String, dynamic> json) {
    final rawAudiences = json['audiences'];
    final rawCurrent = json['current'];
    final rawNext = json['next'];

    return GroupRule(
      id: json['id']?.toString() ?? '',
      cohortId: json['cohort_id']?.toString() ?? '',
      cohortName: json['cohort_name']?.toString() ?? '',
      audiences: rawAudiences is List
          ? rawAudiences
                .map((raw) => GroupAudience.fromWire(raw?.toString()))
                .nonNulls
                .toList()
          : const [],
      mode: GroupRuleMode.fromWire(json['mode']?.toString()),
      startsOn: json['starts_on']?.toString() ?? '',
      endsOn: json['ends_on']?.toString(),
      canEdit: json['can_edit'] == true,
      setByName: json['set_by_name']?.toString(),
      reaches: (json['reaches'] as num?)?.toInt() ?? 0,
      current: GroupRuleVersion.fromJson(
        rawCurrent is Map<String, dynamic> ? rawCurrent : const {},
      ),
      next: rawNext is Map<String, dynamic>
          ? GroupRuleVersion.fromJson(rawNext)
          : null,
    );
  }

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
}
