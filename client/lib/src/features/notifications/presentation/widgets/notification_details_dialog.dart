import 'dart:async';
import 'dart:convert';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/presentation/widgets/notification_details_photo.dart';
import 'package:church_admin/src/features/notifications/presentation/widgets/notification_details_sender.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Notification;

class NotificationDetailsDialog extends ConsumerStatefulWidget {
  final Notification notification;

  const NotificationDetailsDialog({
    required this.notification,
    super.key,
  });

  @override
  ConsumerState<NotificationDetailsDialog> createState() =>
      _NotificationDetailsDialogState();
}

class _NotificationDetailsDialogState
    extends ConsumerState<NotificationDetailsDialog> {
  late final senderDataFuture = ref
      .read(databaseServiceProvider)
      .users
      .streamSingleById(id: notification.senderUID)
      .first;

  Notification get notification => widget.notification;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notifications;
    final rawQuery = notification.additionalData?['query'];
    final query = rawQuery == null ? null : _queryOf(rawQuery);

    return AlertDialog(
      title: Text(
        notification.title,
        key: NotificationDetailsDialogKeys.title,
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.85,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(notification.body),
                  if (notification.imageURL case final imageUrl?)
                    NotificationDetailsPhoto(imageUrl: imageUrl),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (notification.senderUID !=
                NotificationsService.localNotificationSenderUID)
              NotificationDetailsSender(senderDataFuture: senderDataFuture),
            Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                DateFormat(
                  texts.details.sentTimePattern,
                  'ar-EG',
                ).format(
                  notification.sentTime,
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (query != null)
          FilledButton(
            onPressed: () => _openResultsOf(query, context),
            child: Text(texts.details.openSearchResults),
          ),
        FilledButton(
          onPressed: Navigator.of(context).pop,
          child: Text(texts.details.ok),
        ),
      ],
    );
  }

  AdvancedQuery _queryOf(dynamic rawQueryData) {
    var queryData = rawQueryData;

    if (queryData is String) {
      queryData = json.decode(queryData);
    } else if (queryData is Map) {
      queryData = queryData.cast<String, dynamic>();
    }

    return AdvancedQuery.fromJson(queryData as Map<String, Object?>);
  }

  void _openResultsOf(AdvancedQuery query, BuildContext context) {
    AnalyticsService.I.track(NotificationSearchResultsOpen(notification));
    unawaited(AdvancedSearchRoute(initialQuery: query).push(context));
  }
}

abstract final class NotificationDetailsDialogKeys extends WidgetKeys {
  static const Key title = ValueKey((NotificationDetailsDialogKeys, #title));
}
