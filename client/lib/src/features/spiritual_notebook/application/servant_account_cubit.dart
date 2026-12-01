import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantAccountCubit extends Cubit<ServantAccountState> {
  final CoreNotebookApi _notebookApi;
  final Uuid _uuid;

  ServantAccountCubit({
    required CoreNotebookApi notebookApi,
    Uuid uuid = const Uuid(),
  }) : _notebookApi = notebookApi,
       _uuid = uuid,
       super(const ServantAccountState());

  Future<void> load(String profileId) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final results = await Future.wait([
        _notebookApi.getFollowers(profileId),
        _notebookApi.getInbox(profileId),
        _notebookApi.getNotificationPrefs(profileId),
      ]);
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          followers: results[0] as List<FollowerView>,
          inbox: () => results[1] as InboxPage,
          prefs: results[2] as List<NotificationPref>,
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.message,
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
      emit(state.copyWith(errorMessage: () => exception.message));
    }
  }

  Future<void> markInboxRead(String profileId, InboxItem item) async {
    if (item.isRead) return;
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
            unreadCount: (current.unreadCount - 1).clamp(0, 9999),
          ),
        ),
      );
    } on CoreApiException {
      return;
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
      emit(state.copyWith(errorMessage: () => exception.message));
    }
  }
}
