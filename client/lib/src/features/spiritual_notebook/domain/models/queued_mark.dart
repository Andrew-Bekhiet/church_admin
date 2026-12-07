import 'package:equatable/equatable.dart';

class QueuedMark extends Equatable {
  final String opId;
  final String profileId;
  final String day;
  final String item;
  final int value;
  final DateTime createdAt;

  @override
  List<Object?> get props => [opId, profileId, day, item, value, createdAt];

  const QueuedMark({
    required this.opId,
    required this.profileId,
    required this.day,
    required this.item,
    required this.value,
    required this.createdAt,
  });

  factory QueuedMark.fromJson(Map<String, dynamic> json) => QueuedMark(
    opId: json['op_id']?.toString() ?? '',
    profileId: json['profile_id']?.toString() ?? '',
    day: json['day']?.toString() ?? '',
    item: json['item']?.toString() ?? '',
    value: (json['value'] as num?)?.toInt() ?? 0,
    createdAt:
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );

  /// Whether [other] sets the same item of the same day: the Core keeps
  /// only the value sent last, so the later of the two replaces the earlier.
  bool isForSameItemAs(QueuedMark other) =>
      profileId == other.profileId && day == other.day && item == other.item;

  Map<String, dynamic> toJson() => {
    'op_id': opId,
    'profile_id': profileId,
    'day': day,
    'item': item,
    'value': value,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}
