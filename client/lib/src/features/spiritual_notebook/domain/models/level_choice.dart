import 'package:equatable/equatable.dart';

/// A level and its part: picked by hand, or the one he has.
class LevelChoice extends Equatable {
  final int level;
  final int part;

  @override
  List<Object?> get props => [level, part];

  const LevelChoice({required this.level, required this.part});

  const LevelChoice.orFirst({int? level, int? part})
    : this(level: level ?? 1, part: part ?? 1);
}
