import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineMarkQueue {
  static const String _storageKey = 'spiritual_core.offline_marks.v1';

  final Future<SharedPreferences> Function() _getPreferences;
  bool _isFlushing = false;

  OfflineMarkQueue({
    Future<SharedPreferences> Function()? getPreferences,
  }) : _getPreferences = getPreferences ?? SharedPreferences.getInstance;

  Future<List<QueuedMark>> readAll() async {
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

  Future<void> enqueue(QueuedMark mark) async {
    final current = await readAll();
    await _save([...current, mark]);
  }

  Future<DayView?> flush(
    Future<DayView> Function(QueuedMark mark) sendMark,
  ) async {
    if (_isFlushing) return null;
    _isFlushing = true;

    DayView? latestDay;
    try {
      final pending = await readAll();
      final remaining = <QueuedMark>[];

      for (int i = 0; i < pending.length; i++) {
        final mark = pending[i];
        try {
          latestDay = await sendMark(mark);
        } on CoreConflictException {
          continue;
        } on CoreValidationException {
          continue;
        } on CoreApiException {
          remaining.addAll(pending.sublist(i));
          break;
        }
      }

      await _save(remaining);
    } finally {
      _isFlushing = false;
    }

    return latestDay;
  }

  Future<void> clear() async {
    final preferences = await _getPreferences();
    await preferences.remove(_storageKey);
  }

  Future<void> _save(List<QueuedMark> marks) async {
    final preferences = await _getPreferences();
    await preferences.setString(
      _storageKey,
      jsonEncode([for (final mark in marks) mark.toJson()]),
    );
  }
}
