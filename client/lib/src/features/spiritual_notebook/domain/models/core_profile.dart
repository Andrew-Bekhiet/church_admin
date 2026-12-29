import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_profile.freezed.dart';
part 'core_profile.g.dart';

@coreModel
@coreFromJson
class CoreProfile with _$CoreProfile {
  static Object? _knownFeatures(Map<dynamic, dynamic> json, String key) =>
      CoreJson.list(json, key)
          ?.where(
            (raw) =>
                CoreFeature.values.any((feature) => feature.wireName == raw),
          )
          .toList();

  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: '')
  final String displayName;

  final String? stage;

  @JsonKey(
    defaultValue: CoreProfileRole.self,
    unknownEnumValue: CoreProfileRole.self,
  )
  final CoreProfileRole role;

  final String? programId;

  /// The features on for the profile; one this version does not know is
  /// left out.
  @JsonKey(readValue: _knownFeatures, defaultValue: <CoreFeature>{})
  final Set<CoreFeature> features;

  @JsonKey(defaultValue: false)
  final bool pinProtected;

  const CoreProfile({
    required this.id,
    required this.displayName,
    required this.role,
    required this.features,
    required this.pinProtected,
    this.stage,
    this.programId,
  });

  factory CoreProfile.fromJson(Json json) => _$CoreProfileFromJson(json);

  bool hasFeature(CoreFeature feature) => features.contains(feature);
}
