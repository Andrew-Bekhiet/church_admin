import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_profile.freezed.dart';
part 'core_profile.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class CoreProfile with _$CoreProfile {
  /// The features at [key] that this version knows.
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
