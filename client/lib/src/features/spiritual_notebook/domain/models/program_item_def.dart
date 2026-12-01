import 'package:equatable/equatable.dart';

class ProgramItemDef extends Equatable {
  final String key;
  final String type;
  final int target;
  final bool core;
  final String? reminderTime;
  final String? calendar;

  @override
  List<Object?> get props => [key, type, target, core, reminderTime, calendar];

  const ProgramItemDef({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
    this.reminderTime,
    this.calendar,
  });

  factory ProgramItemDef.fromJson(Map<String, dynamic> json) => ProgramItemDef(
    key: json['key']?.toString() ?? '',
    type: json['type']?.toString() ?? 'check',
    target: (json['target'] as num?)?.toInt() ?? 1,
    core: json['core'] == true,
    reminderTime: json['reminder_time']?.toString(),
    calendar: json['calendar']?.toString(),
  );
}
