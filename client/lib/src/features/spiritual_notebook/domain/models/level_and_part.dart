import 'package:equatable/equatable.dart';

/// A level and its part.
class LevelAndPart extends Equatable {
  final int level;
  final int part;

  @override
  List<Object?> get props => [level, part];

  const LevelAndPart({required this.level, required this.part});

  const LevelAndPart.orFirst({int? level, int? part})
    : this(level: level ?? 1, part: part ?? 1);
}
