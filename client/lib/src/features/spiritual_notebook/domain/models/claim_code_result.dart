import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'claim_code_result.freezed.dart';
part 'claim_code_result.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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
