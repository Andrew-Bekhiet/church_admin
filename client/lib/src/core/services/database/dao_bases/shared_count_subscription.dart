import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

class SharedCountSubscription {
  final Stream<int?> Function(List<Filter>? where) _subscribeToCount;
  final LoggingService _loggingService;

  List<Filter>? _where;
  ValueStream<int?>? _counts;
  StreamSubscription<int?>? _connection;
  bool _hasEnded = false;

  SharedCountSubscription(
    this._subscribeToCount, {
    required this._loggingService,
  });

  Stream<int?> reuseOrReopenCountsFor(List<Filter>? where) {
    if (_counts case final counts?
        when !_hasEnded && const ListEquality<Filter>().equals(where, _where)) {
      return counts;
    }

    unawaited(
      _connection?.cancel().catchError(
        (Object error, StackTrace stackTrace) => _loggingService.warning(
          LogRecord(
            message: 'Cancelling the replaced count subscription failed',
            moduleName: '$SharedCountSubscription',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      ),
    );
    _where = where;
    _hasEnded = false;
    final counts = _subscribeToCount(where)
        .doOnError((_, _) => _hasEnded = true)
        .doOnDone(() => _hasEnded = true)
        .publishValue();
    _connection = counts.connect();

    return _counts = counts;
  }

  Future<void> cancel() async => _connection?.cancel();
}
