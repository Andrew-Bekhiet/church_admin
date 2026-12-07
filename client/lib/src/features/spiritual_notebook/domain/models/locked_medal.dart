import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class LockedMedal extends Equatable {
  final String key;
  final String category;
  final String grade;
  final String? conditionType;
  final int? conditionAtLeast;
  final MedalProgress? progress;

  /// Its name and how it is earned, looked up by [key].
  CoreMedal get definition => CoreMedal.of(key);

  @override
  List<Object?> get props => [
    key,
    category,
    grade,
    conditionType,
    conditionAtLeast,
    progress,
  ];

  const LockedMedal({
    required this.key,
    required this.category,
    required this.grade,
    this.conditionType,
    this.conditionAtLeast,
    this.progress,
  });

  factory LockedMedal.fromJson(Map<String, dynamic> json) {
    final rawCondition = json['condition'];
    final rawProgress = json['progress'];

    return LockedMedal(
      key: json['key']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      grade: json['grade']?.toString() ?? 'bronze',
      conditionType: rawCondition is Map<String, dynamic>
          ? rawCondition['type']?.toString()
          : null,
      conditionAtLeast: rawCondition is Map<String, dynamic>
          ? (rawCondition['at_least'] as num?)?.toInt()
          : null,
      progress: rawProgress is Map<String, dynamic>
          ? MedalProgress.fromJson(rawProgress)
          : null,
    );
  }
}
