import 'package:equatable/equatable.dart';

class CoreProfile extends Equatable {
  final String id;
  final String displayName;
  final String? stage;
  final String role;
  final String? programId;
  final Set<String> features;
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
      role: json['role']?.toString() ?? 'self',
      programId: json['program_id']?.toString(),
      features: rawFeatures is List
          ? rawFeatures.map((e) => e.toString()).toSet()
          : const {},
      pinProtected: json['pin_protected'] == true,
    );
  }

  bool hasFeature(String key) => features.contains(key);
}
