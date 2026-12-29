import 'dart:async';
import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Notification;

class NotificationDetailsDialog extends StatelessWidget {
  final Notification notification;

  late final senderDataFuture = DatabaseService.I.users
      .streamSingleById(id: notification.senderUID)
      .first;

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

  NotificationDetailsDialog({
    required this.notification,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
                  'التاريخ: yyyy/M/d\nالساعة: h:m a',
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
            child: const Text('فتح نتائج البحث'),
          ),
        FilledButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('حسنًا'),
        ),
      ],
    );
  }
}

abstract final class NotificationDetailsDialogKeys extends WidgetKeys {
  static const Key title = ValueKey((NotificationDetailsDialogKeys, #title));
}
