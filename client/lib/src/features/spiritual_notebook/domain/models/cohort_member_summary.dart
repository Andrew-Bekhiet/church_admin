import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_tree.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cohort_member_summary.freezed.dart';
part 'cohort_member_summary.g.dart';

@coreModel
@coreFromJson
class CohortMemberSummary with _$CohortMemberSummary {
  /// How many days `days_7d` holds: the last seven, today last.
  static const int lastDaysCount = 7;

  // Each of the [lastDaysCount] days at [key], complete or not; null for
  // any other number of days, so they are left out rather than misread.
  static Object? _lastDays(Map<dynamic, dynamic> json, String key) =>
      switch (CoreJson.list(json, key)) {
        final days? when days.length == lastDaysCount => [
          for (final day in days) day == true,
        ],
        _ => null,
      };

  static Object? _trimmedName(Map<dynamic, dynamic> json, String key) =>
      switch (json[key]) {
        final String name when name.trim().isNotEmpty => name.trim(),
        _ => null,
      };

  @JsonKey(defaultValue: '')
  final String personRef;

  @JsonKey(defaultValue: false)
  final bool linked;

  @JsonKey(defaultValue: false)
  final bool markedToday;

  @JsonKey(name: 'complete_days_7d', defaultValue: 0)
  final int completeDaysLast7;

  @JsonKey(defaultValue: 0)
  final int streak;

  @JsonKey(defaultValue: 1)
  final int level;

  @JsonKey(defaultValue: 1)
  final int part;

  @JsonKey(defaultValue: false)
  final bool needsEncouragement;

  /// A state this version does not know reads as no tree.
  @JsonKey(
    defaultValue: TreeThirstState.none,
    unknownEnumValue: TreeThirstState.none,
  )
  final TreeThirstState treeThirstState;

  final String? lastCommunion;

  /// Whether each of the last seven Cairo days was complete, oldest first;
  /// empty from a Core older than `days_7d`.
  @JsonKey(name: 'days_7d', readValue: _lastDays, defaultValue: <bool>[])
  final List<bool> lastDays;

  /// Null from a Core older than `tree`.
  @JsonKey(fromJson: CohortMemberTree.tryFromJson)
  final CohortMemberTree? tree;

  /// The name a `core:` member wrote when he joined from a class link; null
  /// for everyone Church Admin knows.
  @JsonKey(readValue: _trimmedName)
  final String? displayName;

  bool get isCoreOnlyPerson =>
      personRef.startsWith(ResolvedPersonInfo.corePersonPrefix);

  /// A linked member whose tree needs water.
  bool get isThirsty => linked && treeThirstState.needsAttention;

  /// Whether today is complete; from a Core older than `days_7d`, whether he
  /// marked anything today.
  bool get completedToday => lastDays.lastOrNull ?? markedToday;

  const CohortMemberSummary({
    required this.personRef,
    required this.linked,
    required this.markedToday,
    required this.completeDaysLast7,
    required this.streak,
    required this.level,
    required this.part,
    required this.needsEncouragement,
    required this.treeThirstState,
    this.lastDays = const [],
    this.lastCommunion,
    this.tree,
    this.displayName,
  });

  factory CohortMemberSummary.fromJson(Json json) =>
      _$CohortMemberSummaryFromJson(json);
}
