import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// One of the Core's medals (`/medals`), earned or still locked. Its name
/// and art live in the app, by [key].
sealed class Medal extends Equatable {
  final String key;
  final MedalCategory category;

  /// Null for a grade this app does not know: its art draws neutral.
  final MedalGrade? grade;

  /// Its name and description, looked up by [key].
  CoreMedal get definition => CoreMedal.of(key);

  /// What earns it, in words.
  String get earnedBy;

  @override
  List<Object?> get props => [key, category, grade];

  const Medal({required this.key, required this.category, required this.grade});
}

final class EarnedMedal extends Medal {
  /// Null when the Core's `awarded_on` is not a day.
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

  factory EarnedMedal.fromJson(Map<String, dynamic> json) => EarnedMedal(
    key: json['key']?.toString() ?? '',
    category: MedalCategory.fromWire(json['category']?.toString()),
    grade: MedalGrade.tryParse(json['grade']?.toString()),
    awardedOn: CairoDay.tryParseWire(json['awarded_on']?.toString()),
  );
}

final class LockedMedal extends Medal {
  /// Null when the Core sends none.
  final MedalCondition? condition;

  /// How far along it is; null when the Core cannot tell.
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

  factory LockedMedal.fromJson(Map<String, dynamic> json) {
    final rawProgress = json['progress'];

    return LockedMedal(
      key: json['key']?.toString() ?? '',
      category: MedalCategory.fromWire(json['category']?.toString()),
      grade: MedalGrade.tryParse(json['grade']?.toString()),
      condition: MedalCondition.tryFromJson(json['condition']),
      progress: rawProgress is Map<String, dynamic>
          ? MedalProgress.fromJson(rawProgress)
          : null,
    );
  }
}
