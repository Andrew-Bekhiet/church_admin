import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class MedalCollection extends Equatable {
  final List<EarnedMedal> earned;
  final List<LockedMedal> locked;

  int get totalCount => earned.length + locked.length;

  @override
  List<Object?> get props => [earned, locked];

  const MedalCollection({
    required this.earned,
    required this.locked,
  });

  factory MedalCollection.fromJson(Map<String, dynamic> json) {
    final rawEarned = json['earned'];
    final rawLocked = json['locked'];

    return MedalCollection(
      earned: rawEarned is List
          ? rawEarned
                .whereType<Map<String, dynamic>>()
                .map(EarnedMedal.fromJson)
                .toList()
          : const [],
      locked: rawLocked is List
          ? rawLocked
                .whereType<Map<String, dynamic>>()
                .map(LockedMedal.fromJson)
                .toList()
          : const [],
    );
  }
}
