import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/features/data_entry/domain/models/to_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'invitation.freezed.dart';
part 'invitation.g.dart';

@freezed
@JsonSerializable()
class Invitation with _$Invitation implements ToJson {
  final String id;

  final String userUid;

  final String code;

  @LocalDateTimeConverter()
  final DateTime createdAt;

  @LocalDateTimeConverter()
  final DateTime expiresAt;

  @LocalDateTimeConverter()
  final DateTime? claimedAt;

  bool get isClaimed => claimedAt != null;

  const Invitation({
    required this.id,
    required this.userUid,
    required this.code,
    required this.createdAt,
    required this.expiresAt,
    this.claimedAt,
  });

  factory Invitation.fromJson(Map<String, Object?> json) =>
      _$InvitationFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$InvitationToJson(this);

  bool isActiveAt(DateTime now) => !isClaimed && expiresAt.isAfter(now);

  bool isExpiredAt(DateTime now) => !isClaimed && !expiresAt.isAfter(now);
}
