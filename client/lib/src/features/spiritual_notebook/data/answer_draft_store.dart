import 'dart:async';
import 'dart:convert';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers begun and not saved. They hold private words, so nothing here
/// logs more than the kind of a failure.
class AnswerDraftStore {
  static const String _prefix = 'spiritualNotebook.answerDraft.v1';

  /// Far past the days the Core still takes an answer for.
  static const int keptDays = 7;

  final Future<SharedPreferences> Function() _getPreferences;
  final LoggingService _loggingService;

  // One after the other, so a write under way cannot bring back what was
  // removed after it.
  Future<void> _last = Future.value();

  AnswerDraftStore({
    required this._loggingService,
    Future<SharedPreferences> Function()? getPreferences,
  }) : _getPreferences = getPreferences ?? SharedPreferences.getInstance;

  Future<StoredAnswerDraft?> read(AnswerDraftId id) => _queued(
    (preferences) => _decoded(preferences.getString(_keyOf(id))),
  );

  Future<void> write(AnswerDraftId id, StoredAnswerDraft stored) =>
      _queued((preferences) async {
        await preferences.setString(_keyOf(id), jsonEncode(stored.toJson()));
      });

  /// Drops the drafts of the days before [day].
  Future<void> removeOlderThan(CairoDay day) => _queued((preferences) async {
    for (final key in _keysIn(preferences)) {
      final drafted = switch (key.split('.')) {
        [..., final day, _] => CairoDay.tryParseWire(day),
        _ => null,
      };
      if (drafted != null && day.daysSince(drafted) > 0) {
        await preferences.remove(key);
      }
    }
  });

  Future<void> remove(AnswerDraftId id) =>
      _queued((preferences) => preferences.remove(_keyOf(id)));

  /// Keeps what was written after [saved] was sent.
  Future<void> removeIfHolds(AnswerDraftId id, AnswerDraft saved) =>
      _queued((preferences) async {
        if (_decoded(preferences.getString(_keyOf(id)))?.draft == saved) {
          await preferences.remove(_keyOf(id));
        }
      });

  Future<void> clear() => _queued((preferences) async {
    for (final key in _keysIn(preferences)) {
      await preferences.remove(key);
    }
  });

  Future<T?> _queued<T>(
    FutureOr<T?> Function(SharedPreferences preferences) run,
  ) {
    final result = _last.then((_) async {
      try {
        return await run(await _getPreferences());
      } on Exception catch (error, stackTrace) {
        await _log(error, stackTrace);

        return null;
      }
    });
    _last = result.then<void>((_) => null, onError: (Object _) => null);

    return result;
  }

  Future<void> _log(Object error, StackTrace stackTrace) =>
      _loggingService.exception(
        LogRecord(
          moduleName: '$AnswerDraftStore',
          error: error.runtimeType,
          stackTrace: stackTrace,
        ),
      );

  List<String> _keysIn(SharedPreferences preferences) => preferences
      .getKeys()
      .where((key) => key.startsWith('$_prefix.'))
      .toList();

  // A draft another version of the app wrote may hold a field of another
  // type, which fails as an [Error]: it reads as no draft.
  StoredAnswerDraft? _decoded(String? raw) {
    if (raw == null) return null;
    try {
      return switch (jsonDecode(raw)) {
        final Map<String, dynamic> json => StoredAnswerDraft.fromJson(json),
        _ => null,
      };
    } on Object catch (error, stackTrace) {
      unawaited(_log(error, stackTrace));

      return null;
    }
  }

  String _keyOf(AnswerDraftId id) =>
      '$_prefix.${id.profileId}.${id.day}.${id.itemKey}';
}
