import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class AdminFeatureRow extends Equatable {
  final String scope;
  final String ref;
  final String name;
  final Map<String, AdminFeatureCell> features;

  @override
  List<Object?> get props => [scope, ref, name, features];

  const AdminFeatureRow({
    required this.scope,
    required this.ref,
    required this.name,
    required this.features,
  });

  factory AdminFeatureRow.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];

    return AdminFeatureRow(
      scope: json['scope']?.toString() ?? 'service',
      ref: json['ref']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      features: rawFeatures is Map
          ? {
              for (final entry in rawFeatures.entries)
                if (entry.value case final Map<String, dynamic> cellJson)
                  entry.key.toString(): AdminFeatureCell.fromJson(cellJson),
            }
          : const {},
    );
  }
}
