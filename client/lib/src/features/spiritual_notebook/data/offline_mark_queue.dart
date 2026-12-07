import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Marks made with no network, kept on the device until the Core takes them.
///
/// The Core sets an item's value; it does not add to it. So the queue keeps
/// one mark per profile, day and item (the latest), sends them oldest first,
/// and each keeps the `op_id` of the tap that made it.
class OfflineMarkQueue {
  static const String _storageKey = 'spiritualNotebook.offlineMarks.v1';

  /// Where earlier builds kept the queue; moved to [_storageKey] once.
  static const String _legacyStorageKey = 'spiritual_core.offline_marks.v1';
  static const int _firstClientErrorStatus = 400;
  static const int _firstServerErrorStatus = 500;

  final Future<SharedPreferences> Function() _getPreferences;
  Future<void> _lastChange = Future.value();
  Future<List<QueuedMark>>? _runningSend;
  late final Future<void> _legacyMarksMoved = _moveLegacyMarks();

  OfflineMarkQueue({
    Future<SharedPreferences> Function()? getPreferences,
  }) : _getPreferences = getPreferences ?? SharedPreferences.getInstance;

  Future<List<QueuedMark>> readAll() async {
    await _legacyMarksMoved;
    final preferences = await _getPreferences();
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(QueuedMark.fromJson)
          .toList();
    } on FormatException {
      return const [];
    }
  }

  /// Adds [mark] at the end and drops a queued mark for the same item of the
  /// same day: only the latest value may reach the Core.
  Future<void> enqueue(QueuedMark mark) => _change(
    (marks) => [
      for (final queued in marks)
        if (!queued.isForSameItemAs(mark)) queued,
      mark,
    ],
  );

  /// Sends the queued marks oldest first until one fails for a reason that
  /// may pass (no network, a server error, a rate limit, the session).
  ///
  /// A mark the Core refuses for good (a closed day, an item no longer in the
  /// rule, a feature turned off, …) is dropped so it never blocks the marks
  /// behind it; the dropped marks are returned so the servant can be told.
  /// A mark queued while this runs is sent in the same run. While a run is
  /// going, another call waits for it to end and returns nothing refused:
  /// the running one reports its refusals.
  Future<List<QueuedMark>> sendQueuedMarksUntilFirstFailure(
    Future<void> Function(QueuedMark mark) sendMark,
  ) async {
    if (_runningSend case final running?) {
      await running;

      return const [];
    }

    final run = _sendUntilFirstFailure(sendMark);
    _runningSend = run;
    try {
      return await run;
    } finally {
      if (identical(_runningSend, run)) _runningSend = null;
    }
  }

  Future<List<QueuedMark>> _sendUntilFirstFailure(
    Future<void> Function(QueuedMark mark) sendMark,
  ) async {
    final refused = <QueuedMark>[];
    while (true) {
      final mark = (await readAll()).firstOrNull;
      if (mark == null) break;

      try {
        await sendMark(mark);
      } on CoreApiException catch (exception) {
        final isRefusedForGood = _isRefusedForGood(exception);
        if (!isRefusedForGood) break;
        refused.add(mark);
      }
      await _change(
        (marks) => [
          for (final queued in marks)
            if (queued.opId != mark.opId) queued,
        ],
      );
    }

    return refused;
  }

  /// Sends what can be sent, then forgets every mark left, for a sign-out.
  /// Returns how many marks were lost: refused by the Core or never sent.
  Future<int> sendQueuedMarksThenClear(
    Future<void> Function(QueuedMark mark) sendMark,
  ) async {
    final refused = await sendQueuedMarksUntilFirstFailure(sendMark);
    final unsent = await readAll();
    await clear();

    return refused.length + unsent.length;
  }

  Future<void> clear() => _change((_) => const []);

  Future<void> _moveLegacyMarks() async {
    final preferences = await _getPreferences();
    final legacy = preferences.getString(_legacyStorageKey);
    if (legacy == null) return;

    if (!preferences.containsKey(_storageKey)) {
      await preferences.setString(_storageKey, legacy);
    }
    await preferences.remove(_legacyStorageKey);
  }

  bool _isRefusedForGood(CoreApiException exception) => switch (exception) {
    CoreConflictException() ||
    CoreValidationException() ||
    CoreForbiddenException() ||
    CoreFeatureDisabledException() ||
    CoreNotFoundException() => true,
    CoreServerException(:final statusCode?) =>
      statusCode >= _firstClientErrorStatus &&
          statusCode < _firstServerErrorStatus,
    _ => false,
  };

  /// Applies [update] to the stored marks one change at a time, so a mark
  /// queued while another is being removed is never lost.
  Future<void> _change(
    List<QueuedMark> Function(List<QueuedMark> marks) update,
  ) {
    final change = _lastChange.then((_) async {
      final marks = update(await readAll());
      final preferences = await _getPreferences();
      if (marks.isEmpty) {
        await preferences.remove(_storageKey);

        return;
      }
      await preferences.setString(
        _storageKey,
        jsonEncode([for (final mark in marks) mark.toJson()]),
      );
    });
    _lastChange = change.catchError((Object _) => null);

    return change;
  }
}
