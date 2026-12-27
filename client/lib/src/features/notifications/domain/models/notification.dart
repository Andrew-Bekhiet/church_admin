import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification.freezed.dart';
part 'notification.g.dart';

@immutable
@freezed
@JsonSerializable()
class Notification with _$Notification {
  static String? _getImageURL(RemoteMessage message) {
    if (message.data['imageURL'] case final String imageUrl) return imageUrl;

    switch (CurrentPlatformService.I.effectiveValue) {
      case PlatformValue.android:
        return message.notification?.android?.imageUrl;

      case PlatformValue.ios:
        return message.notification?.apple?.imageUrl;

      case PlatformValue.web:
        return message.notification?.web?.image;

      default:
        return null;
    }
  }

  final String id;
  final String title;
  final String body;
  @LocalDateTimeConverter()
  final DateTime sentTime;
  final String senderUID;
  final String? imageURL;
  final NotificationType type;
  final Json? additionalData;

  const Notification({
    required this.id,
    required this.title,
    required this.body,
    required this.sentTime,
    required this.senderUID,
    this.type = NotificationType.remote,
    this.imageURL,
    this.additionalData,
  });

  factory Notification.fromJson(Map<String, Object?> json) =>
      _$NotificationFromJson(json);

  factory Notification.fromRemoteMessage(RemoteMessage message) => Notification(
    id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
    type: NotificationType.values.byName(
      message.data['type'] as String? ?? NotificationType.remote.name,
    ),
    body:
        (message.notification?.body ??
                message.data['body'] ??
                message.data['content'])
            as String,
    title: (message.notification?.title ?? message.data['title']) as String,
    sentTime: message.sentTime ?? DateTime.now(),
    senderUID: message.data['senderUID'] as String,
    imageURL: _getImageURL(message),
    additionalData: message.data,
  );

  Map<String, dynamic> toJson() => _$NotificationToJson(this);
}

enum NotificationType {
  local,
  remote,
  manualPushRemote,
  triggerShorebirdUpdate,
}
