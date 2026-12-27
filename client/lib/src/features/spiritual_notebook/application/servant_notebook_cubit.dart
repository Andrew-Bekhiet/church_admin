import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/optimistic_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/tree_watering.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/future_pair_wait.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';

typedef _ItemOfDay = ({String day, String item});

/// The servant's own notebook: one day and the week strip.
///
/// It loads for the profile [SpiritualNotebookBootstrapCubit] holds, and
/// again whenever that profile changes. Marks kept offline go out when it
/// loads and when the network comes back, which also loads again a day that
/// failed to load. A mark the Core takes that fills a drop of the day's
/// water brings a new [TreeWatering]; its answer also updates the day in the
/// week strip.
class ServantNotebookCubit extends Cubit<ServantNotebookState>
    with CoreWriteRunner<ServantNotebookState> {
  static const int _weekStripDays = 7;

  final CoreNotebookApi _notebookApi;
  final OfflineMarkQueue _offlineQueue;
  final SpiritualNotebookBootstrapCubit _bootstrap;
  final FeatureFlagsRepository _featureFlags;
  @override
  final Uuid uuid;

  // The `op_id` of the latest tap on each item of a day: an older tap that
  // fails for want of network must not be queued over it.
  final Map<_ItemOfDay, String> _latestOpIds = {};

  // The shown day as the Core last sent it, with each tap still waiting
  // for its answer drawn over it.
  final OptimisticDay _optimisticDay = OptimisticDay();

  // The mark being sent for each item of a day: the next tap on the same
  // item waits for it, so the Core gets the taps in order.
  final Map<_ItemOfDay, Future<void>> _sendingMarks = {};

  StreamSubscription<CoreProfile>? _profileSubscription;
  StreamSubscription<bool>? _reconnectSubscription;
  String? _profileId;
  int _loadSeq = 0;
  bool _isRecordingSacrament = false;

  /// Whether the notebook still shows its «بيتا» chip.
  bool get isBeta => _featureFlags.isSpiritualNotebookBeta;

  ServantNotebookCubit({
    this.uuid = const Uuid(),
    CoreNotebookApi? notebookApi,
    OfflineMarkQueue? offlineQueue,
    SpiritualNotebookBootstrapCubit? bootstrap,
    FeatureFlagsRepository? featureFlags,
    Stream<bool>? connectivity,
  }) : _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       _offlineQueue =
           offlineQueue ??
           globalProviderContainer.read(offlineMarkQueueProvider),
       _bootstrap = bootstrap ?? SpiritualNotebookBootstrapCubit.I,
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(ServantNotebookLoading(selectedDay: CairoDay.today().wire)) {
    _profileSubscription = _bootstrap.stream
        .startWith(_bootstrap.state)
        .map((bootstrapState) => bootstrapState.profile)
        .whereType<CoreProfile>()
        .where((profile) => profile.hasFeature(CoreFeature.notebook))
        .distinct((previous, next) => previous.id == next.id)
        .listen((profile) {
          _profileId = profile.id;
          unawaited(sendQueuedMarksThenLoadDay(state.selectedDay));
        });
    _reconnectSubscription =
        (connectivity ?? ConnectivityService.I.connectivityStream)
            .distinct()
            .skip(1)
            .where((isConnected) => isConnected)
            .listen((_) => unawaited(_catchUpAfterReconnect()));
  }

  Future<void> refresh() => sendQueuedMarksThenLoadDay(state.selectedDay);

  /// Draws [day], returned by a write of [itemKey] made elsewhere, so that it
  /// shows even if loading it again fails or brings an older day.
  void showDay(DayView day, {required String itemKey}) {
    final shown = state;
    if (shown is! ServantNotebookLoaded || shown.dayView.day != day.day) return;
    _optimisticDay.keepIfNewer(day, itemKey: itemKey);
    emit(_optimisticDay.drawOver(shown));
  }

  /// Sends the marks kept offline first, so the day comes back with them,
  /// then loads [day]. Answers to marks still in flight are ignored from
  /// here on: the day loaded now is newer.
  Future<void> sendQueuedMarksThenLoadDay(String day) async {
    final profileId = _profileId;
    if (profileId == null) return;

    final loadId = ++_loadSeq;
    _optimisticDay.reload();
    final previous = state;
    emit(
      previous is ServantNotebookLoaded
          ? ServantNotebookReloading.of(previous, selectedDay: day)
          : ServantNotebookLoading(selectedDay: day),
    );

    final refusedCount = await _sendQueuedMarks();
    if (isClosed || loadId != _loadSeq) return;

    try {
      final today = CairoDay.today();
      final (dayView, weekDays) = await (
        _notebookApi.getDay(profileId, day),
        _notebookApi.getDayRange(
          profileId,
          from: today.plusDays(1 - _weekStripDays).wire,
          to: today.wire,
        ),
      ).waitRethrowingFirstError();
      final queued = await _offlineQueue.readAll();
      if (isClosed || loadId != _loadSeq) return;

      _optimisticDay.load(dayView);
      final loaded = _optimisticDay.drawOver(
        ServantNotebookLoaded(
          selectedDay: day,
          dayView: dayView,
          weekDays: weekDays,
          today: today,
          queuedMarksCount: queued.length,
        ),
      );
      emit(
        refusedCount > 0
            ? ServantNotebookNotified.from(
                loaded,
                QueuedMarksRefused(refusedCount),
              )
            : loaded,
      );
    } on CoreApiException catch (error) {
      if (isClosed || loadId != _loadSeq) return;
      if (error is CoreFeatureDisabledException) _reloadFeatures();
      emit(switch ((error, previous)) {
        (CoreFeatureDisabledException(), _) => ServantNotebookFeatureDisabled(
          selectedDay: day,
        ),
        (_, final ServantNotebookLoaded shown) => ServantNotebookNotified.from(
          shown,
          ServantActionFailed(error),
        ),
        _ => ServantNotebookLoadFailed(selectedDay: day, error: error),
      });
    }
  }

  /// Sets [itemKey] of the shown day to [value], at once on screen.
  ///
  /// A tap waits for the previous tap on the same item, and while earlier
  /// marks wait in the offline queue it waits behind them, so the Core never
  /// takes an older value after a newer one.
  Future<void> markItem({required String itemKey, required int value}) async {
    final profileId = _profileId;
    final shown = state;
    if (profileId == null ||
        shown is! ServantNotebookLoaded ||
        !shown.dayView.editable) {
      return;
    }

    final loadId = _loadSeq;
    final mark = QueuedMark(
      opId: uuid.v4(),
      profileId: profileId,
      day: shown.dayView.day,
      item: itemKey,
      value: value,
      createdAt: clock.now().toUtc(),
    );
    final itemOfDay = (day: mark.day, item: mark.item);
    _latestOpIds[itemOfDay] = mark.opId;
    _optimisticDay.draw(mark, shownBefore: shown.dayView);
    emit(
      shown.copyWith(dayView: shown.dayView.withOptimisticMark(itemKey, value)),
    );

    final previousSend = _sendingMarks[itemOfDay];
    final sending = Completer<void>();
    _sendingMarks[itemOfDay] = sending.future;
    try {
      await previousSend;
      await _sendMark(mark, loadId);
    } finally {
      sending.complete();
      if (identical(_sendingMarks[itemOfDay], sending.future)) {
        unawaited(_sendingMarks.remove(itemOfDay));
      }
    }
  }

  /// Records [kind] on the day shown. A second tap while one is being
  /// recorded does nothing.
  Future<void> recordSacrament(SacramentKind kind) async {
    final profileId = _profileId;
    final shown = state;
    if (profileId == null ||
        shown is! ServantNotebookLoaded ||
        _isRecordingSacrament) {
      return;
    }
    _isRecordingSacrament = true;

    final date = shown.dayView.day;
    try {
      await runCoreWrite(
        action: (#recordSacrament, kind, date),
        content: null,
        write: (opId) => _notebookApi.recordSacrament(
          profileId: profileId,
          opId: opId,
          kind: kind.wire,
          date: date,
        ),
        onSuccess: (_) => _notified(SacramentRecorded(kind)),
        onFailure: (error) => _notified(ServantActionFailed(error)),
      );
    } finally {
      _isRecordingSacrament = false;
    }
  }

  // Sends [mark], tapped while load [loadId] was the latest; while
  // earlier marks wait offline, it goes out behind them.
  Future<void> _sendMark(QueuedMark mark, int loadId) async {
    final hasQueuedMarks = (await _offlineQueue.readAll()).isNotEmpty;
    if (hasQueuedMarks) {
      await _offlineQueue.enqueue(mark);
      await _sendQueuedMarksAndShowCount();

      return;
    }

    try {
      final updated = await _notebookApi.markItem(
        profileId: mark.profileId,
        day: mark.day,
        opId: mark.opId,
        item: mark.item,
        value: mark.value,
      );
      _showMarkAnswer(updated, mark: mark, loadId: loadId);
    } on CoreNetworkException {
      final isLatestTapOnItem =
          _latestOpIds[(day: mark.day, item: mark.item)] == mark.opId;
      if (!isLatestTapOnItem) return;
      await _offlineQueue.enqueue(mark);
      await _showQueuedCount();
    } on CoreApiException catch (error) {
      if (error is CoreFeatureDisabledException) _reloadFeatures();
      final wasDrawn = _optimisticDay.stopDrawing(mark) != null;
      if (_shownDayOf(mark, loadId) case final shown?
          when wasDrawn && shown.showsPickedDay) {
        emit(
          ServantNotebookNotified.from(
            _optimisticDay.drawOver(shown),
            ServantActionFailed(error),
          ),
        );
      }
    }
  }

  // The shown day, while an answer to [mark], sent while load [loadId] was
  // the latest, may still change it: the day has not loaded again since,
  // and it is [mark]'s day.
  ServantNotebookLoaded? _shownDayOf(QueuedMark mark, int loadId) =>
      switch (state) {
        final ServantNotebookLoaded shown
            when !isClosed &&
                loadId == _loadSeq &&
                shown.dayView.day == mark.day =>
          shown,
        _ => null,
      };

  // Sends the offline queue, showing each answer as its own mark's, and
  // returns how many marks the Core refused for good; those are no longer
  // drawn.
  Future<int> _sendQueuedMarks() async {
    final loadId = _loadSeq;
    final refused = await _offlineQueue.sendQueuedMarksUntilFirstFailure(
      (mark) async => _showMarkAnswer(
        await _notebookApi.sendQueuedMark(mark),
        mark: mark,
        loadId: loadId,
      ),
    );
    for (final mark in refused) {
      _optimisticDay.stopDrawing(mark);
    }

    return refused.length;
  }

  // Shows the Core's [updated] day after [mark], sent while load [loadId]
  // was the latest, as [OptimisticDay] draws it. Once the day loaded again
  // or another day is shown, the answer changes nothing; while another day
  // picked loads, it is only kept. Only the latest tap on an item waters
  // the tree or celebrates a streak.
  void _showMarkAnswer(
    DayView updated, {
    required QueuedMark mark,
    required int loadId,
  }) {
    final shownBefore = _optimisticDay.stopDrawing(mark);
    final shown = _shownDayOf(mark, loadId);
    if (shown == null) return;

    _optimisticDay.keepIfNewer(updated, itemKey: mark.item);
    if (!shown.showsPickedDay) return;
    final loaded = _optimisticDay
        .drawOver(shown)
        .copyWith(
          watering:
              shownBefore != null &&
                  updated.fillsDrop(mark.item, before: shownBefore)
              ? TreeWatering(mark.item)
              : null,
        );
    final milestone = shownBefore == null
        ? null
        : updated.progress.streakMilestone;
    emit(switch (milestone) {
      final days? => ServantNotebookNotified.from(
        loaded,
        StreakMilestoneReached(days),
      ),
      null => loaded,
    });
  }

  // Once the network is back, a day that failed to load loads again, after
  // the marks kept offline; any other state only sends those marks.
  Future<void> _catchUpAfterReconnect() => switch (state) {
    ServantNotebookLoadFailed(:final selectedDay) => sendQueuedMarksThenLoadDay(
      selectedDay,
    ),
    _ => _sendQueuedMarksAndShowCount(),
  };

  Future<void> _sendQueuedMarksAndShowCount() async {
    final refusedCount = await _sendQueuedMarks();
    if (isClosed) return;
    _tellRefusedMarks(refusedCount);
    await _showQueuedCount();
  }

  void _tellRefusedMarks(int refusedCount) {
    if (refusedCount == 0) return;
    if (state case final ServantNotebookLoaded loaded
        when loaded.showsPickedDay) {
      emit(
        ServantNotebookNotified.from(
          _optimisticDay.drawOver(loaded),
          QueuedMarksRefused(refusedCount),
        ),
      );
    }
  }

  Future<void> _showQueuedCount() async {
    final queued = await _offlineQueue.readAll();
    if (isClosed) return;
    if (state case final ServantNotebookLoaded loaded) {
      emit(
        _optimisticDay
            .drawOver(loaded)
            .copyWith(queuedMarksCount: queued.length),
      );
    }
  }

  // [notice] over the shown day; none while no day is shown.
  ServantNotebookNotified? _notified(ServantNotice notice) => switch (state) {
    final ServantNotebookLoaded loaded => ServantNotebookNotified.from(
      loaded,
      notice,
    ),
    _ => null,
  };

  // A feature turned off answers 403 `feature_disabled`: reload the profile
  // so its `features` hide the notebook.
  void _reloadFeatures() => unawaited(_bootstrap.load(force: true));

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    await _reconnectSubscription?.cancel();

    return super.close();
  }
}
