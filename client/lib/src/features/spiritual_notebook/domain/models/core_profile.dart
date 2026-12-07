import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class CoreProfile extends Equatable {
  final String id;
  final String displayName;
  final String? stage;
  final CoreProfileRole role;
  final String? programId;
  final Set<CoreFeature> features;
  final bool pinProtected;

  @override
  List<Object?> get props => [
    id,
    displayName,
    stage,
    role,
    programId,
    features,
    pinProtected,
  ];

  const CoreProfile({
    required this.id,
    required this.displayName,
    required this.role,
    required this.features,
    required this.pinProtected,
    this.stage,
    this.programId,
  });

  factory CoreProfile.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];

    return CoreProfile(
      id: json['id']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      stage: json['stage']?.toString(),
      role: CoreProfileRole.fromWire(json['role']?.toString()),
      programId: json['program_id']?.toString(),
      features: rawFeatures is List
          ? {
              for (final raw in rawFeatures)
                if (CoreFeature.tryParse(raw?.toString()) case final feature?)
                  feature,
            }
          : const {},
      pinProtected: json['pin_protected'] == true,
    );
  }

  bool hasFeature(CoreFeature feature) => features.contains(feature);
}
