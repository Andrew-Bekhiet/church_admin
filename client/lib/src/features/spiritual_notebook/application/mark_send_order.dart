import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';

typedef _ItemOfDay = ({String day, String item});

/// Sends the taps on one item of a day one at a time, so the Core gets them
/// in order.
class MarkSendOrder {
  // The `op_id` of the latest tap on each item of a day: an older tap that
  // fails for want of network must not be queued over it.
  final Map<_ItemOfDay, String> _latestOpIds = {};

  // The mark being sent for each item of a day.
  final Map<_ItemOfDay, Future<void>> _sendingMarks = {};

  Future<void> sendAfterEarlierTaps(
    QueuedMark mark, {
    required Future<void> Function() send,
  }) async {
    final itemOfDay = (day: mark.day, item: mark.item);
    _latestOpIds[itemOfDay] = mark.opId;

    final previousSend = _sendingMarks[itemOfDay];
    final sending = Completer<void>();
    _sendingMarks[itemOfDay] = sending.future;
    try {
      await previousSend;
      await send();
    } finally {
      sending.complete();
      if (identical(_sendingMarks[itemOfDay], sending.future)) {
        unawaited(_sendingMarks.remove(itemOfDay));
      }
    }
  }

  bool isLatestTapOnItem(QueuedMark mark) =>
      _latestOpIds[(day: mark.day, item: mark.item)] == mark.opId;
}
