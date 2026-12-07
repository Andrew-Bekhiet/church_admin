import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class EarnedMedal extends Equatable {
  final String key;
  final String category;
  final String grade;
  final String awardedOn;

  /// Its name and how it is earned, looked up by [key].
  CoreMedal get definition => CoreMedal.of(key);

  @override
  List<Object?> get props => [key, category, grade, awardedOn];

  const EarnedMedal({
    required this.key,
    required this.category,
    required this.grade,
    required this.awardedOn,
  });

  factory EarnedMedal.fromJson(Map<String, dynamic> json) => EarnedMedal(
    key: json['key']?.toString() ?? '',
    category: json['category']?.toString() ?? '',
    grade: json['grade']?.toString() ?? 'bronze',
    awardedOn: json['awarded_on']?.toString() ?? '',
  );
}
