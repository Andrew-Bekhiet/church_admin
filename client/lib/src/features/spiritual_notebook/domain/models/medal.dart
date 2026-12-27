import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'medal.g.dart';

/// One of the Core's medals (`/medals`), earned or still locked. Its name
/// and art live in the app, by [key].
///
/// Equality stays with Equatable, whose props both kinds share through this
/// base.
sealed class Medal extends Equatable {
  @JsonKey(defaultValue: '')
  final String key;

  /// A category this version does not know is another category.
  @JsonKey(
    defaultValue: MedalCategory.other,
    unknownEnumValue: MedalCategory.other,
  )
  final MedalCategory category;

  /// Null for a grade this app does not know: its art draws neutral.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final MedalGrade? grade;

  /// Its name and description, looked up by [key].
  CoreMedal get definition => CoreMedal.of(key);

  /// What earns it, in words.
  String get earnedBy;

  @override
  List<Object?> get props => [key, category, grade];

  const Medal({required this.key, required this.category, required this.grade});
}

@coreFromJson
final class EarnedMedal extends Medal {
  /// Null when the Core's `awarded_on` is not a day.
  @JsonKey(fromJson: CairoDay.tryParseWire)
  final CairoDay? awardedOn;

  /// An earned medal comes without its condition: the catalog says what
  /// earned it.
  @override
  String get earnedBy => definition.description;

  @override
  List<Object?> get props => [...super.props, awardedOn];

  const EarnedMedal({
    required this.awardedOn,
    required super.key,
    required super.category,
    required super.grade,
  });

  factory EarnedMedal.fromJson(Json json) => _$EarnedMedalFromJson(json);
}

@coreFromJson
final class LockedMedal extends Medal {
  /// Null when the Core sends none.
  @JsonKey(fromJson: MedalCondition.tryFromJson)
  final MedalCondition? condition;

  /// How far along it is; null when the Core cannot tell.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final MedalProgress? progress;

  /// From its condition, else from the catalog.
  @override
  String get earnedBy => condition?.description ?? definition.description;

  /// What is still missing, in words («يومين»); null without [progress].
  String? get remainingInWords => switch (progress) {
    final progress? =>
      condition?.type?.amountInWords(progress.remaining) ??
          progress.remaining.inArabicDigits,
    null => null,
  };

  @override
  List<Object?> get props => [...super.props, condition, progress];

  const LockedMedal({
    required super.key,
    required super.category,
    required super.grade,
    this.condition,
    this.progress,
  });

  factory LockedMedal.fromJson(Json json) => _$LockedMedalFromJson(json);
}
