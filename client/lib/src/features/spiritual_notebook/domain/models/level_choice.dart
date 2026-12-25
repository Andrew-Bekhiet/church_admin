import 'package:equatable/equatable.dart';

/// A level and part picked by hand for a person.
class LevelChoice extends Equatable {
  final int level;
  final int part;

  @override
  List<Object?> get props => [level, part];

  const LevelChoice({required this.level, required this.part});

  const LevelChoice.orFirst({int? level, int? part})
    : this(level: level ?? 1, part: part ?? 1);
}
