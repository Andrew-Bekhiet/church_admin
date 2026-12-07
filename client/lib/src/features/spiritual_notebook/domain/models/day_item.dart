import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class DayItem extends Equatable {
  final String key;
  final CoreItemType type;
  final int target;
  final int value;
  final bool core;

  bool get isCheck => type == CoreItemType.check;

  bool get isCompleted => value >= target && target > 0;

  @override
  List<Object?> get props => [key, type, target, value, core];

  const DayItem({
    required this.key,
    required this.type,
    required this.target,
    required this.value,
    required this.core,
  });

  factory DayItem.fromJson(Map<String, dynamic> json) => DayItem(
    key: json['key']?.toString() ?? '',
    type: CoreItemType.fromWire(json['type']?.toString()),
    target: (json['target'] as num?)?.toInt() ?? 1,
    value: (json['value'] as num?)?.toInt() ?? 0,
    core: json['core'] == true,
  );

  DayItem copyWith({int? value}) => DayItem(
    key: key,
    type: type,
    target: target,
    value: value ?? this.value,
    core: core,
  );
}
