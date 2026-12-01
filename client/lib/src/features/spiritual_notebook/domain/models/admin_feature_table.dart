import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class AdminFeatureTable extends Equatable {
  final List<AdminFeatureKey> features;
  final List<AdminFeatureRow> rows;

  @override
  List<Object?> get props => [features, rows];

  const AdminFeatureTable({required this.features, required this.rows});

  factory AdminFeatureTable.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];
    final rawRows = json['rows'];

    return AdminFeatureTable(
      features: rawFeatures is List
          ? rawFeatures
                .whereType<Map<String, dynamic>>()
                .map(AdminFeatureKey.fromJson)
                .toList()
          : const [],
      rows: rawRows is List
          ? rawRows
                .whereType<Map<String, dynamic>>()
                .map(AdminFeatureRow.fromJson)
                .toList()
          : const [],
    );
  }
}
