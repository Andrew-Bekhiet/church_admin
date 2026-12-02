import 'dart:math' as math;

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantAccountCubit extends Cubit<ServantAccountState> {
  final CoreNotebookApi _notebookApi;
  final Uuid _uuid;
  final Set<String> _markingReadIds = {};

  ServantAccountCubit({
    required this._notebookApi,
    this._uuid = const Uuid(),
  }) : super(const ServantAccountState());

  Future<void> load(String profileId) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final results = await Future.wait([
        _notebookApi.getFollowers(profileId),
        _notebookApi.getInbox(profileId),
        _notebookApi.getNotificationPrefs(profileId),
        _notebookApi.getItemReminders(profileId),
      ]);
      if (isClosed) return;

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
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> generateClaimCode(String profileId) async {
    try {
      final code = await _notebookApi.createClaimCode(
        profileId: profileId,
        opId: _uuid.v4(),
      );
      if (isClosed) return;
      emit(state.copyWith(claimCode: () => code));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: () => exception.userMessage));
    }
  }

  Future<void> markInboxRead(String profileId, InboxItem item) async {
    if (item.isRead || !_markingReadIds.add(item.id)) return;
    try {
      final updated = await _notebookApi.markInboxItemRead(
        profileId: profileId,
        itemId: item.id,
        opId: _uuid.v4(),
      );
      if (isClosed) return;
      final current = state.inbox;
      if (current == null) return;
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
    } on CoreApiException {
      return;
    } finally {
      _markingReadIds.remove(item.id);
    }
  }

  Future<void> togglePref(
    String profileId,
    NotificationPref pref,
    bool enabled,
  ) async {
    try {
      final updated = await _notebookApi.updateNotificationPrefs(
        profileId: profileId,
        opId: _uuid.v4(),
        items: [
          NotificationPref(
            kind: pref.kind,
            enabled: enabled,
            time: pref.time,
          ),
        ],
      );
      if (isClosed) return;
      emit(state.copyWith(prefs: updated));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: () => exception.userMessage));
    }
  }

  Future<void> loadMoreInbox(String profileId) async {
    if (state.isLoadingMoreInbox || !state.hasMoreInbox) return;
    final current = state.inbox;
    final cursor = current?.nextCursor;
    if (current == null || cursor == null || cursor.isEmpty) return;

    emit(state.copyWith(isLoadingMoreInbox: true, errorMessage: () => null));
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
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> toggleItemReminder(
    String profileId,
    ItemReminder reminder,
    bool enabled,
  ) async {
    try {
      final updated = await _notebookApi.updateItemReminders(
        profileId: profileId,
        opId: _uuid.v4(),
        items: [
          ItemReminder(
            key: reminder.key,
            enabled: enabled,
            time: reminder.time,
            defaultTime: reminder.defaultTime,
          ),
        ],
      );
      if (isClosed) return;
      emit(state.copyWith(itemReminders: updated));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: () => exception.userMessage));
    }
  }
}
