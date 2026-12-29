import 'dart:async';
import 'dart:math' as math;

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/future_quadruple_wait.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';

/// The servant's account: who follows him, his inbox, which notifications
/// he gets, and the code that opens his notebook in the makhdoum app.
///
/// It loads for the profile [SpiritualNotebookBootstrapCubit] holds, and
/// again whenever that profile changes.
class ServantAccountCubit extends Cubit<ServantAccountState>
    with CoreWriteRunner<ServantAccountState> {
  final CoreNotebookApi _notebookApi;
  final SpiritualNotebookBootstrapCubit _bootstrap;
  @override
  final Uuid uuid;

  // Inbox items being marked read: a second tap must not count twice.
  final Set<String> _markingReadIds = {};

  StreamSubscription<CoreProfile>? _profileSubscription;
  String? _profileId;
  int _loadSeq = 0;

  ServantAccountLoaded? get _loaded => switch (state) {
    final ServantAccountLoaded loaded => loaded,
    _ => null,
  };

  ServantAccountCubit({
    this.uuid = const Uuid(),
    CoreNotebookApi? notebookApi,
    SpiritualNotebookBootstrapCubit? bootstrap,
  }) : _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       _bootstrap = bootstrap ?? SpiritualNotebookBootstrapCubit.I,
       super(const ServantAccountLoading()) {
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

  /// Loads the account; a reload keeps what is shown and tells the servant
  /// when it fails.
  Future<void> load() async {
    final profileId = _profileId;
    if (profileId == null) return;

    final loadId = ++_loadSeq;
    if (state is ServantAccountLoadFailed) emit(const ServantAccountLoading());
    try {
      final (followers, inbox, prefs, itemReminders) = await (
        _notebookApi.getFollowers(profileId),
        _notebookApi.getInbox(profileId),
        _notebookApi.getNotificationPrefs(profileId),
        _notebookApi.getItemReminders(profileId),
      ).waitRethrowingFirstError();
      if (isClosed || loadId != _loadSeq) return;

      final shownNames = {
        for (final reminder in _loaded?.itemReminders ?? <ItemReminder>[])
          reminder.key: reminder.name,
      };
      emit(
        ServantAccountLoaded(
          followers: followers,
          inbox: inbox,
          prefs: prefs,
          itemReminders: [
            for (final reminder in itemReminders)
              reminder.named(shownNames[reminder.key]),
          ],
          claimCode: _loaded?.claimCode,
          isGeneratingClaimCode: _loaded?.isGeneratingClaimCode ?? false,
          isLoadingMoreInbox: _loaded?.isLoadingMoreInbox ?? false,
        ),
      );
      await _nameVersesReminders(profileId, loadId);
    } on CoreApiException catch (error) {
      if (isClosed || loadId != _loadSeq) return;
      emit(
        _notified(ServantActionFailed(error)) ??
            ServantAccountLoadFailed(error),
      );
    }
  }

  // The Core lists verses reminders with no title, so their names come from
  // the rule. Only names change once it answers, so a write made meanwhile
  // stays; a rule that cannot be read changes nothing.
  Future<void> _nameVersesReminders(String profileId, int loadId) async {
    final hasVerses =
        _loaded?.itemReminders.any(
          (reminder) => reminder.key.startsWith(RuleItem.verseKeyPrefix),
        ) ??
        false;
    if (!hasVerses) return;
    try {
      final rule = await _notebookApi.getRule(profileId);
      final loaded = _loaded;
      if (isClosed || loadId != _loadSeq || loaded == null) return;
      final week = RuleWeek.of(rule.weekdays);

      emit(
        loaded.copyWith(
          itemReminders: [
            for (final reminder in loaded.itemReminders)
              reminder.named(week.itemWith(reminder.key)?.whole.nameInRule),
          ],
        ),
      );
    } on CoreApiException {
      return;
    }
  }

  /// Asks for a new claim code. A second tap while one is coming does
  /// nothing.
  Future<void> generateClaimCode() async {
    final profileId = _profileId;
    final loaded = _loaded;
    if (profileId == null || loaded == null || loaded.isGeneratingClaimCode) {
      return;
    }
    emit(loaded.copyWith(isGeneratingClaimCode: true));

    await runCoreWrite(
      action: #generateClaimCode,
      content: null,
      write: (opId) =>
          _notebookApi.createClaimCode(profileId: profileId, opId: opId),
      onSuccess: (code) =>
          _loaded?.copyWith(claimCode: code, isGeneratingClaimCode: false),
      onFailure: (error) => switch (_loaded) {
        final current? => ServantAccountNotified.from(
          current.copyWith(isGeneratingClaimCode: false),
          ServantActionFailed(error),
        ),
        null => null,
      },
    );
  }

  Future<void> markInboxRead(InboxItem item) async {
    final profileId = _profileId;
    if (profileId == null || item.isRead || !_markingReadIds.add(item.id)) {
      return;
    }

    try {
      await runCoreWrite(
        action: (#markInboxRead, item.id),
        content: null,
        write: (opId) => _notebookApi.markInboxItemRead(
          profileId: profileId,
          itemId: item.id,
          opId: opId,
        ),
        onSuccess: (updated) => switch (_loaded) {
          final current? => current.copyWith(
            inbox: InboxPage(
              items: [
                for (final existing in current.inbox.items)
                  if (existing.id == item.id) updated else existing,
              ],
              nextCursor: current.inbox.nextCursor,
              unreadCount: math.max(0, current.inbox.unreadCount - 1),
            ),
          ),
          null => null,
        },
        onFailure: (error) => _notified(ServantActionFailed(error)),
      );
    } finally {
      _markingReadIds.remove(item.id);
    }
  }

  Future<void> loadMoreInbox() async {
    final profileId = _profileId;
    final loaded = _loaded;
    final cursor = loaded?.inbox.nextCursor;
    if (profileId == null ||
        loaded == null ||
        loaded.isLoadingMoreInbox ||
        cursor == null ||
        cursor.isEmpty) {
      return;
    }

    emit(loaded.copyWith(isLoadingMoreInbox: true));
    try {
      final nextPage = await _notebookApi.getInbox(profileId, cursor: cursor);
      final current = _loaded;
      if (isClosed || current == null) return;
      emit(
        current.copyWith(
          isLoadingMoreInbox: false,
          inbox: InboxPage(
            items: [...current.inbox.items, ...nextPage.items],
            nextCursor: nextPage.nextCursor,
            unreadCount: nextPage.unreadCount,
          ),
        ),
      );
    } on CoreApiException catch (error) {
      final current = _loaded;
      if (isClosed || current == null) return;
      emit(
        ServantAccountNotified.from(
          current.copyWith(isLoadingMoreInbox: false),
          ServantActionFailed(error),
        ),
      );
    }
  }

  /// Switches [pref]. The Core answers with every preference; only [pref]
  /// is taken from it, so an answer that comes after a later switch's
  /// cannot put back that switch's old value.
  Future<void> setPrefEnabled(NotificationPref pref, bool enabled) async {
    final profileId = _profileId;
    if (profileId == null) return;

    await runCoreWrite(
      action: (#setPrefEnabled, pref.kind),
      content: enabled,
      write: (opId) => _notebookApi.updateNotificationPrefs(
        profileId: profileId,
        opId: opId,
        items: [
          NotificationPref(kind: pref.kind, enabled: enabled, time: pref.time),
        ],
      ),
      onSuccess: (answer) => switch ((
        _loaded,
        answer.firstWhereOrNull((saved) => saved.kind == pref.kind),
      )) {
        (final current?, final saved?) => current.copyWith(
          prefs: [
            for (final shown in current.prefs)
              if (shown.kind == pref.kind) saved else shown,
          ],
        ),
        _ => null,
      },
      onFailure: (error) => _notified(ServantActionFailed(error)),
    );
  }

  /// Switches [reminder], taking only [reminder] from the Core's answer as
  /// [setPrefEnabled] does.
  Future<void> setItemReminderEnabled(
    ItemReminder reminder,
    bool enabled,
  ) async {
    final profileId = _profileId;
    if (profileId == null) return;

    await runCoreWrite(
      action: (#setItemReminderEnabled, reminder.key),
      content: enabled,
      write: (opId) => _notebookApi.updateItemReminders(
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
      onSuccess: (answer) => switch ((
        _loaded,
        answer.firstWhereOrNull((saved) => saved.key == reminder.key),
      )) {
        (final current?, final saved?) => current.copyWith(
          itemReminders: [
            for (final shown in current.itemReminders)
              if (shown.key == reminder.key) saved.named(shown.name) else shown,
          ],
        ),
        _ => null,
      },
      onFailure: (error) => _notified(ServantActionFailed(error)),
    );
  }

  ServantAccountNotified? _notified(ServantNotice notice) => switch (_loaded) {
    final loaded? => ServantAccountNotified.from(loaded, notice),
    null => null,
  };

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();

    return super.close();
  }
}
