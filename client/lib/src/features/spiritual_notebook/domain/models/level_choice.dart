import 'package:equatable/equatable.dart';

/// A level and part picked by hand for a person.
class LevelChoice extends Equatable {
  final int level;
  final int part;

  @override
  List<Object?> get props => [level, part];

  const LevelChoice({required this.level, required this.part});
}
