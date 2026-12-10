import 'package:equatable/equatable.dart';

class ProgramTreeStageDef extends Equatable {
  final int stage;
  final String name;
  final int part;
  final int parts;
  final int fromCompleteDays;
  final int enduresDays;

  @override
  List<Object?> get props => [
    stage,
    name,
    part,
    parts,
    fromCompleteDays,
    enduresDays,
  ];

  const ProgramTreeStageDef({
    required this.stage,
    required this.name,
    required this.part,
    required this.parts,
    required this.fromCompleteDays,
    required this.enduresDays,
  });

  factory ProgramTreeStageDef.fromJson(Map<String, dynamic> json) =>
      ProgramTreeStageDef(
        stage: (json['stage'] as num?)?.toInt() ?? 1,
        name: json['name']?.toString() ?? 'seed',
        part: (json['part'] as num?)?.toInt() ?? 1,
        parts: (json['parts'] as num?)?.toInt() ?? 1,
        fromCompleteDays: (json['from_complete_days'] as num?)?.toInt() ?? 1,
        enduresDays: (json['endures_days'] as num?)?.toInt() ?? 7,
      );
}
