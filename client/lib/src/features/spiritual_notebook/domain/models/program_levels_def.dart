import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ProgramLevelsDef extends Equatable {
  final int count;
  final int partsPerLevel;
  final int daysPerPart;
  final List<String> names;

  @override
  List<Object?> get props => [count, partsPerLevel, daysPerPart, names];

  const ProgramLevelsDef({
    required this.count,
    required this.partsPerLevel,
    required this.daysPerPart,
    required this.names,
  });

  factory ProgramLevelsDef.fromJson(Map<String, dynamic> json) {
    final rawNames = json['names'];

    return ProgramLevelsDef(
      count: (json['count'] as num?)?.toInt() ?? 8,
      partsPerLevel: (json['parts_per_level'] as num?)?.toInt() ?? 3,
      daysPerPart: (json['days_per_part'] as num?)?.toInt() ?? 120,
      names: rawNames is List
          ? rawNames.map((e) => e.toString()).toList()
          : const [],
    );
  }

  String nameForLevel(int level) {
    final index = level - 1;
    if (index >= 0 && index < names.length) return names[index];

    return 'المستوى ${level.inArabicDigits}';
  }
}
