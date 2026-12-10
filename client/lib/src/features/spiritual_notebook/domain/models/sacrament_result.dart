import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sacrament_result.freezed.dart';
part 'sacrament_result.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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
