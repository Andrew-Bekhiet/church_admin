import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_contact.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'person_summary.freezed.dart';
part 'person_summary.g.dart';

@freezed
@coreFromJson
class PersonSummary with _$PersonSummary {
  @JsonKey(defaultValue: '')
  final String personRef;

  @JsonKey(defaultValue: false)
  final bool linked;

  final String? stage;
  final int? level;
  final int? part;
  final int? streak;
  final int? longestStreak;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final TreeSnapshot? tree;

  @JsonKey(name: 'complete_days_7d')
  final int? completeDaysLast7;

  @JsonKey(name: 'complete_days_30d')
  final int? recentMonthCompleteDays;

  final int? medals;
  final String? lastConfession;
  final String? lastCommunion;

  @JsonKey(defaultValue: false)
  final bool needsEncouragement;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final PersonContact? contact;

  LevelAndPart get levelAndPart =>
      LevelAndPart.orFirst(level: level, part: part);

  const PersonSummary({
    required this.personRef,
    required this.linked,
    required this.needsEncouragement,
    this.stage,
    this.level,
    this.part,
    this.streak,
    this.longestStreak,
    this.tree,
    this.completeDaysLast7,
    this.recentMonthCompleteDays,
    this.medals,
    this.lastConfession,
    this.lastCommunion,
    this.contact,
  });

  factory PersonSummary.fromJson(Json json) => _$PersonSummaryFromJson(json);
}
