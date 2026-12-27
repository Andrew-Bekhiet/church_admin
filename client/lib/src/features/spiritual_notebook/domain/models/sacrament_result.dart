import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sacrament_result.freezed.dart';
part 'sacrament_result.g.dart';

@coreModel
@coreFromJson
class SacramentResult with _$SacramentResult {
  @JsonKey(defaultValue: '')
  final String kind;

  @JsonKey(defaultValue: '')
  final String date;

  @JsonKey(defaultValue: 'self')
  final String source;

  final String? lastConfession;
  final String? lastCommunion;

  const SacramentResult({
    required this.kind,
    required this.date,
    required this.source,
    this.lastConfession,
    this.lastCommunion,
  });

  factory SacramentResult.fromJson(Json json) =>
      _$SacramentResultFromJson(json);
}
