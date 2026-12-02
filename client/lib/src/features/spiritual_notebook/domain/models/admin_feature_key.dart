import 'package:equatable/equatable.dart';

class AdminFeatureKey extends Equatable {
  final String key;
  final String name;

  @override
  List<Object?> get props => [key, name];

  const AdminFeatureKey({required this.key, required this.name});

  factory AdminFeatureKey.fromJson(Map<String, dynamic> json) =>
      AdminFeatureKey(
        key: json['key']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
      );
}
