import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'claim_code_result.freezed.dart';
part 'claim_code_result.g.dart';

@coreModel
@coreFromJson
class ClaimCodeResult with _$ClaimCodeResult {
  @JsonKey(defaultValue: '')
  final String code;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? expiresAt;

  const ClaimCodeResult({
    required this.code,
    this.expiresAt,
  });

  factory ClaimCodeResult.fromJson(Json json) =>
      _$ClaimCodeResultFromJson(json);
}
