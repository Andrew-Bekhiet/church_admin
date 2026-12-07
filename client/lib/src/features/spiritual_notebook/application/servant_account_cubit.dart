import 'dart:async';
import 'dart:math' as math;

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';

/// The servant's account: who follows him, his inbox, which notifications
/// he gets, and the code that opens his notebook in the makhdoum app.
///
/// It loads for the profile [SpiritualNotebookBootstrapCubit] holds, and
/// again whenever that profile changes.
class ServantAccountCubit extends Cubit<ServantAccountState> {
  static const Object _claimCodeAction = #claimCode;

  final CoreNotebookApi _notebookApi;
  final SpiritualNotebookBootstrapCubit _bootstrap;
  final Uuid _uuid;

  /// One `op_id` per action until the Core answers it, so a retry after a
  /// lost answer is the same action, not a second one.
  final Map<Object, String> _pendingOpIds = {};

  /// Inbox items being marked read: a second tap must not count twice.
  final Set<String> _markingReadIds = {};

  StreamSubscription<CoreProfile>? _profileSubscription;
  String? _profileId;
  int _loadSeq = 0;

  ServantAccountCubit({
    this._uuid = const Uuid(),
    CoreNotebookApi? notebookApi,
    SpiritualNotebookBootstrapCubit? bootstrap,
  }) : _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       _bootstrap = bootstrap ?? SpiritualNotebookBootstrapCubit.I,
       super(const ServantAccountState()) {
    _profileSubscription = _bootstrap.stream
        .startWith(_bootstrap.state)
        .map((bootstrapState) => bootstrapState.profile)
        .whereType<CoreProfile>()
        .distinct((previous, next) => previous.id == next.id)
        .listen((profile) {
          _profileId = profile.id;
          unawaited(load());
        });
  }

  Future<void> load() async {
    final profileId = _profileId;
    if (profileId == null) return;

    final loadId = ++_loadSeq;
    emit(state.copyWith(isLoading: true));
    try {
      final results = await Future.wait([
        _notebookApi.getFollowers(profileId),
        _notebookApi.getInbox(profileId),
        _notebookApi.getNotificationPrefs(profileId),
        _notebookApi.getItemReminders(profileId),
      ]);
      if (isClosed || loadId != _loadSeq) return;

      emit(
        state.copyWith(
          isLoading: false,
          followers: results.first as List<FollowerView>,
          inbox: () => results[1] as InboxPage,
          prefs: results[2] as List<NotificationPref>,
          itemReminders: results[3] as List<ItemReminder>,
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed || loadId != _loadSeq) return;
      emit(
        state.copyWith(
          isLoading: false,
          notice: ServantActionFailed(exception.userMessage),
        ),
      );
    }
  }

  /// Asks for a new claim code. A second tap while one is coming does
  /// nothing.
  Future<void> generateClaimCode() async {
    if (state.isGeneratingClaimCode) return;
    emit(state.copyWith(isGeneratingClaimCode: true));

    final code = await _submit(
      _claimCodeAction,
      (profileId, opId) =>
          _notebookApi.createClaimCode(profileId: profileId, opId: opId),
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        isGeneratingClaimCode: false,
        claimCode: code != null ? () => code : null,
      ),
    );
  }

  Future<void> markInboxRead(InboxItem item) async {
    if (item.isRead || !_markingReadIds.add(item.id)) return;

    final updated = await _submit(
      (#markInboxRead, item.id),
      (profileId, opId) => _notebookApi.markInboxItemRead(
        profileId: profileId,
        itemId: item.id,
        opId: opId,
      ),
    );
    _markingReadIds.remove(item.id);
    final current = state.inbox;
    if (isClosed || updated == null || current == null) return;
    emit(
      state.copyWith(
        inbox: () => InboxPage(
          items: [
            for (final existing in current.items)
              if (existing.id == item.id) updated else existing,
          ],
          nextCursor: current.nextCursor,
          unreadCount: math.max(0, current.unreadCount - 1),
        ),
      ),
    );
  }

  Future<void> loadMoreInbox() async {
    final profileId = _profileId;
    final current = state.inbox;
    final cursor = current?.nextCursor;
    if (profileId == null ||
        state.isLoadingMoreInbox ||
        current == null ||
        cursor == null ||
        cursor.isEmpty) {
      return;
    }

    emit(state.copyWith(isLoadingMoreInbox: true));
    try {
      final nextPage = await _notebookApi.getInbox(profileId, cursor: cursor);
      if (isClosed) return;
      final latest = state.inbox ?? current;
      emit(
        state.copyWith(
          isLoadingMoreInbox: false,
          inbox: () => InboxPage(
            items: [...latest.items, ...nextPage.items],
            nextCursor: nextPage.nextCursor,
            unreadCount: nextPage.unreadCount,
          ),
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingMoreInbox: false,
          notice: ServantActionFailed(exception.userMessage),
        ),
      );
    }
  }

  Future<void> togglePref(NotificationPref pref, bool enabled) async {
    final updated = await _submit(
      (#togglePref, pref.kind, enabled),
      (profileId, opId) => _notebookApi.updateNotificationPrefs(
        profileId: profileId,
        opId: opId,
        items: [
          NotificationPref(kind: pref.kind, enabled: enabled, time: pref.time),
        ],
      ),
    );
    if (isClosed || updated == null) return;
    emit(state.copyWith(prefs: updated));
  }

  Future<void> toggleItemReminder(ItemReminder reminder, bool enabled) async {
    final updated = await _submit(
      (#toggleItemReminder, reminder.key, enabled),
      (profileId, opId) => _notebookApi.updateItemReminders(
        profileId: profileId,
        opId: opId,
        items: [
          ItemReminder(
            key: reminder.key,
            enabled: enabled,
            time: reminder.time,
            defaultTime: reminder.defaultTime,
          ),
        ],
      ),
    );
    if (isClosed || updated == null) return;
    emit(state.copyWith(itemReminders: updated));
  }

  /// Sends one write for [action] with its own `op_id`, kept while the
  /// network fails so the retry is the same action. Answers null after a
  /// failure, which the servant is told about.
  Future<T?> _submit<T>(
    Object action,
    Future<T> Function(String profileId, String opId) send,
  ) async {
    final profileId = _profileId;
    if (profileId == null) return null;

    final opId = _pendingOpIds[action] ??= _uuid.v4();
    try {
      final answer = await send(profileId, opId);
      _pendingOpIds.remove(action);

      return answer;
    } on CoreApiException catch (exception) {
      if (exception is! CoreNetworkException) _pendingOpIds.remove(action);
      if (!isClosed) {
        emit(
          state.copyWith(notice: ServantActionFailed(exception.userMessage)),
        );
      }

      return null;
    }
  }

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();

    return super.close();
  }
}
