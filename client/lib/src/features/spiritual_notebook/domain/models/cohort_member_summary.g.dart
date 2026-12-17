// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'cohort_member_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CohortMemberSummary _$CohortMemberSummaryFromJson(Map json) =>
    CohortMemberSummary(
      personRef: json['person_ref'] as String? ?? '',
      linked: json['linked'] as bool? ?? false,
      markedToday: json['marked_today'] as bool? ?? false,
      completeDaysLast7: (json['complete_days_7d'] as num?)?.toInt() ?? 0,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      part: (json['part'] as num?)?.toInt() ?? 1,
      needsEncouragement: json['needs_encouragement'] as bool? ?? false,
      treeThirstState:
          $enumDecodeNullable(
            _$TreeThirstStateEnumMap,
            json['tree_thirst_state'],
            unknownValue: TreeThirstState.none,
          ) ??
          TreeThirstState.none,
      lastDays:
          (CohortMemberSummary._lastDays(json, 'days_7d') as List<dynamic>?)
              ?.map((e) => e as bool)
              .toList() ??
          [],
      lastCommunion: json['last_communion'] as String?,
      tree: CohortMemberTree.tryFromJson(json['tree']),
      displayName:
          CohortMemberSummary._trimmedName(json, 'display_name') as String?,
    );

const _$TreeThirstStateEnumMap = {
  TreeThirstState.none: 'none',
  TreeThirstState.watered: 'watered',
  TreeThirstState.thirsty: 'thirsty',
  TreeThirstState.wilting: 'wilting',
  TreeThirstState.lastDay: 'last_day',
  TreeThirstState.dead: 'dead',
};
