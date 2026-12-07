import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Sends a cubit's Core writes: one `op_id` per user action, kept until the
/// Core gives a final answer, so retrying the same action after a lost
/// answer (no network, a 5xx) has one effect (church-admin.md §0
/// Conventions). Nothing is emitted once the cubit is closed.
mixin CoreWriteRunner<S> on Cubit<S> {
  final Map<Object, String> _opIdByAction = {};

  /// Makes the `op_id`s.
  Uuid get uuid;

  /// Sends [write] for [action], an equatable value naming the user action
  /// (the same value when the same action is retried), then emits what
  /// [onSuccess] or [onFailure] returns, unless it returns null.
  Future<void> runCoreWrite<T>({
    required Object action,
    required Future<T> Function(String opId) write,
    required S? Function(T result) onSuccess,
    required S? Function(CoreApiException error) onFailure,
  }) async {
    final opId = _opIdByAction.putIfAbsent(action, uuid.v4);
    S? next;
    try {
      final result = await write(opId);
      _opIdByAction.remove(action);
      if (isClosed) return;
      next = onSuccess(result);
    } on CoreApiException catch (error) {
      if (error is! CoreNetworkException && error is! CoreServerException) {
        _opIdByAction.remove(action);
      }
      if (isClosed) return;
      next = onFailure(error);
    }
    if (next != null) emit(next);
  }
}
