import 'package:equatable/equatable.dart';

class NotificationPref extends Equatable {
  final String kind;
  final bool enabled;
  final String? time;

  @override
  List<Object?> get props => [kind, enabled, time];

  const NotificationPref({
    required this.kind,
    required this.enabled,
    this.time,
  });

  factory NotificationPref.fromJson(Map<String, dynamic> json) =>
      NotificationPref(
        kind: json['kind']?.toString() ?? '',
        enabled: json['enabled'] == true,
        time: json['time']?.toString(),
      );

  Map<String, dynamic> toWriteJson() => {
    'kind': kind,
    'enabled': enabled,
    if (time case final value?) 'time': value,
  };
}
