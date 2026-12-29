import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/features/data_entry/domain/models/to_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'fcm_token.freezed.dart';
part 'fcm_token.g.dart';

@freezed
@JsonSerializable()
class FcmToken with _$FcmToken implements ToJson {
  @JsonKey(defaultValue: '')
  final String uid;

  @JsonKey(defaultValue: '')
  final String token;

  @LocalDateTimeConverter()
  final DateTime? createdAt;

  const FcmToken({
    required this.uid,
    required this.token,
    this.createdAt,
  });

  factory FcmToken.fromJson(Map<String, Object?> json) =>
      _$FcmTokenFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$FcmTokenToJson(this);
}
