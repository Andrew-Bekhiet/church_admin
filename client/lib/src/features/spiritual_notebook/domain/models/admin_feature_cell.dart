import 'package:equatable/equatable.dart';

class AdminFeatureCell extends Equatable {
  final bool enabled;
  final String source;

  @override
  List<Object?> get props => [enabled, source];

  const AdminFeatureCell({required this.enabled, required this.source});

  factory AdminFeatureCell.fromJson(Map<String, dynamic> json) =>
      AdminFeatureCell(
        enabled: json['enabled'] == true,
        source: json['source']?.toString() ?? 'none',
      );
}
