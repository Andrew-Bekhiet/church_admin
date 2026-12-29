import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Sends a cubit's Core writes: one `op_id` per user action, kept until the
/// Core gives a final answer, so retrying the same action after a lost answer
/// (no network, a 5xx) has one effect. An action sent with other content
/// takes a new one, and what is pending can be dropped after a fresh read.
/// Nothing is emitted once the cubit is closed.
mixin CoreWriteRunner<S> on Cubit<S> {
  final Map<Object, ({Object? content, String opId})> _pendingByAction = {};

  /// Makes the `op_id`s.
  Uuid get uuid;

  /// Sends [write], then emits what [onSuccess] or [onFailure] returns,
  /// unless it returns null. [action] names what is done and to whom,
  /// [content] is what is written; both are equatable. [content] is for a write
  /// that replaces the one before it: a write that adds something names what it
  /// adds in [action], so going back to it keeps its `op_id`.
  Future<void> runCoreWrite<T>({
    required Object action,
    required Object? content,
    required Future<T> Function(String opId) write,
    required S? Function(T result) onSuccess,
    required S? Function(CoreApiException error) onFailure,
  }) async {
    final opId = switch (_pendingByAction[action]) {
      final pending? when pending.content == content => pending.opId,
      _ => uuid.v4(),
    };
    _pendingByAction[action] = (content: content, opId: opId);
    S? next;
    try {
      final result = await write(opId);
      _forgetUnlessReplaced(action, opId);
      if (isClosed) return;
      next = onSuccess(result);
    } on CoreApiException catch (error) {
      if (!error.isAnswerLost) {
        _forgetUnlessReplaced(action, opId);
      }
      if (isClosed) return;
      next = onFailure(error);
    }
    if (next != null) emit(next);
  }

  /// For a cubit that has just read again what its writes change.
  void forgetPendingWrites() => _pendingByAction.clear();

  void _forgetUnlessReplaced(Object action, String opId) {
    if (_pendingByAction[action]?.opId == opId) _pendingByAction.remove(action);
  }
}
