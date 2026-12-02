import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class TreeThirst extends Equatable {
  final int level;
  final TreeThirstState state;
  final int? hours;
  final DateTime? since;
  final DateTime? diesAt;

  @override
  List<Object?> get props => [level, state, hours, since, diesAt];

  const TreeThirst({
    required this.level,
    required this.state,
    this.hours,
    this.since,
    this.diesAt,
  });

  factory TreeThirst.fromJson(Map<String, dynamic> json) {
    final rawSince = json['since']?.toString();
    final rawDiesAt = json['dies_at']?.toString();

    return TreeThirst(
      level: (json['level'] as num?)?.toInt() ?? 0,
      state: TreeThirstState.fromWire(json['state']?.toString()),
      hours: (json['hours'] as num?)?.toInt(),
      since: rawSince != null ? DateTime.tryParse(rawSince) : null,
      diesAt: rawDiesAt != null ? DateTime.tryParse(rawDiesAt) : null,
    );
  }
}
