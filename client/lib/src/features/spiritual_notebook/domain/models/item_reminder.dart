import 'package:equatable/equatable.dart';

class ItemReminder extends Equatable {
  final String key;
  final bool enabled;
  final String? time;
  final String? defaultTime;

  /// The hour it rings at: his own, or the program's default.
  String? get effectiveTime => time ?? defaultTime;

  @override
  List<Object?> get props => [key, enabled, time, defaultTime];

  const ItemReminder({
    required this.key,
    required this.enabled,
    this.time,
    this.defaultTime,
  });

  factory ItemReminder.fromJson(Map<String, dynamic> json) => ItemReminder(
    key: json['key']?.toString() ?? '',
    enabled: json['enabled'] == true,
    time: json['time']?.toString(),
    defaultTime: json['default_time']?.toString(),
  );

  Map<String, dynamic> toWriteJson() => {
    'key': key,
    'enabled': enabled,
    'time': time,
  };
}
