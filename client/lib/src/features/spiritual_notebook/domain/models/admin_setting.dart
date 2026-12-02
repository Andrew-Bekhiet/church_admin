import 'package:equatable/equatable.dart';

class AdminSetting extends Equatable {
  final String key;
  final Object? value;

  int? get intValue => switch (value) {
    final int v => v,
    final num v => v.toInt(),
    final String s => int.tryParse(s),
    _ => null,
  };

  @override
  List<Object?> get props => [key, value];

  const AdminSetting({required this.key, this.value});

  factory AdminSetting.fromJson(Map<String, dynamic> json) =>
      AdminSetting(key: json['key']?.toString() ?? '', value: json['value']);
}
