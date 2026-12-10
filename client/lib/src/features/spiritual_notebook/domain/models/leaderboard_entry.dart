import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class LeaderboardEntry extends Equatable {
  final int rank;
  final String name;
  final int points;
  final bool me;
  final LeaderboardParts parts;
  final String? personRef;

  @override
  List<Object?> get props => [rank, name, points, me, parts, personRef];

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.points,
    required this.me,
    required this.parts,
    this.personRef,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    final rawParts = json['parts'];

    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      me: json['me'] == true,
      parts: rawParts is Map<String, dynamic>
          ? LeaderboardParts.fromJson(rawParts)
          : LeaderboardParts.fromJson(const {}),
      personRef: json['person_ref']?.toString(),
    );
  }
}
