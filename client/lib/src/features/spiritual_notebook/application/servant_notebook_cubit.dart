import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';

typedef _ItemOfDay = ({String day, String item});

/// The servant's own notebook: one day, the week strip and his medals.
///
/// It loads for the profile [SpiritualNotebookBootstrapCubit] holds, and
/// again whenever that profile changes. Marks kept offline go out when it
/// loads and when the network comes back. A mark the Core takes that fills
/// a drop of the day's water brings a new [TreeWatering]; its answer also
/// updates the day in the week strip, and reads the medals again when it
/// moved the servant's progress.
class ServantNotebookCubit extends Cubit<ServantNotebookState>
    with CoreWriteRunner<ServantNotebookState> {
  static const int _weekStripDays = 7;

  final CoreNotebookApi _notebookApi;
  final OfflineMarkQueue _offlineQueue;
  final SpiritualNotebookBootstrapCubit _bootstrap;
  final FeatureFlagsRepository _featureFlags;
  @override
  final Uuid uuid;

  /// The `op_id` of the latest tap on each item of a day: an older tap that
  /// fails for want of network must not be queued over it.
  final Map<_ItemOfDay, String> _latestOpIds = {};

  /// The mark being sent for each item of a day: the next tap on the same
  /// item waits for it, so the Core gets the taps in order.
  final Map<_ItemOfDay, Future<void>> _sendingMarks = {};

  StreamSubscription<CoreProfile>? _profileSubscription;
  StreamSubscription<bool>? _reconnectSubscription;
  String? _profileId;
  int _loadSeq = 0;
  int _markSeq = 0;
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
            .listen((_) => unawaited(_sendQueuedMarksAndShowCount()));
  }

  Future<void> refresh() => sendQueuedMarksThenLoadDay(state.selectedDay);

  /// Sends the marks kept offline first, so the day comes back with them,
  /// then loads [day]. Answers to marks still in flight are ignored from
  /// here on: the day loaded now is newer.
  Future<void> sendQueuedMarksThenLoadDay(String day) async {
    final profileId = _profileId;
    if (profileId == null) return;

    final loadId = ++_loadSeq;
    _ignorePendingMarkAnswers();
    final previous = state;
    emit(
      previous is ServantNotebookLoaded
          ? ServantNotebookReloading.of(previous, selectedDay: day)
          : ServantNotebookLoading(selectedDay: day),
    );

    final (:refusedCount, lastAnswer: _) = await _sendQueuedMarks();
    if (isClosed || loadId != _loadSeq) return;

    try {
      final today = CairoDay.today();
      final (dayView, weekDays, medals) = await (
        _notebookApi.getDay(profileId, day),
        _notebookApi.getDayRange(
          profileId,
          from: today.plusDays(1 - _weekStripDays).wire,
          to: today.wire,
        ),
        _notebookApi.getMedals(profileId),
      ).waitRethrowingFirstError();
      final queued = await _offlineQueue.readAll();
      if (isClosed || loadId != _loadSeq) return;

      final loaded = ServantNotebookLoaded(
        selectedDay: day,
        dayView: dayView,
        weekDays: weekDays,
        medals: medals,
        today: today,
        queuedMarksCount: queued.length,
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

    final markId = ++_markSeq;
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
    emit(
      shown.copyWith(dayView: shown.dayView.withOptimisticMark(itemKey, value)),
    );

    final previousSend = _sendingMarks[itemOfDay];
    final sending = Completer<void>();
    _sendingMarks[itemOfDay] = sending.future;
    try {
      await previousSend;
      await _sendMark(mark, markId, shownDay: shown.dayView);
    } finally {
      sending.complete();
      if (identical(_sendingMarks[itemOfDay], sending.future)) {
        unawaited(_sendingMarks.remove(itemOfDay));
      }
    }
  }

  /// Records [kind] for today in Cairo. A second tap while one is being
  /// recorded does nothing.
  Future<void> recordSacrament(SacramentKind kind) async {
    final profileId = _profileId;
    if (profileId == null || _isRecordingSacrament) return;
    _isRecordingSacrament = true;

    final date = CairoDay.today().wire;
    try {
      await runCoreWrite(
        action: (#recordSacrament, kind, date),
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

  Future<void> _sendMark(
    QueuedMark mark,
    int markId, {
    required DayView shownDay,
  }) async {
    final hasQueuedMarks = (await _offlineQueue.readAll()).isNotEmpty;
    if (hasQueuedMarks) {
      await _queueBehindEarlierMarks(mark, markId, shownDay: shownDay);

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
      if (isClosed || markId != _markSeq) return;
      _showMarkAnswer(updated, mark: mark, shownDay: shownDay);
    } on CoreNetworkException {
      final isLatestTapOnItem =
          _latestOpIds[(day: mark.day, item: mark.item)] == mark.opId;
      if (!isLatestTapOnItem) return;
      await _offlineQueue.enqueue(mark);
      await _showQueuedCount();
    } on CoreApiException catch (error) {
      if (error is CoreFeatureDisabledException) _reloadFeatures();
      if (isClosed || markId != _markSeq) return;
      if (state case final ServantNotebookLoaded loaded) {
        emit(
          ServantNotebookNotified.from(
            loaded.copyWith(dayView: shownDay),
            ServantActionFailed(error),
          ),
        );
      }
    }
  }

  void _ignorePendingMarkAnswers() => _markSeq++;

  /// Sends the offline queue. Returns how many marks the Core refused for
  /// good and its answer to the last mark that went through.
  Future<({int refusedCount, DayView? lastAnswer})> _sendQueuedMarks() async {
    DayView? lastAnswer;
    final refused = await _offlineQueue.sendQueuedMarksUntilFirstFailure((
      mark,
    ) async {
      lastAnswer = await _notebookApi.sendQueuedMark(mark);
    });

    return (refusedCount: refused.length, lastAnswer: lastAnswer);
  }

  Future<void> _queueBehindEarlierMarks(
    QueuedMark mark,
    int markId, {
    required DayView shownDay,
  }) async {
    await _offlineQueue.enqueue(mark);
    final (:refusedCount, :lastAnswer) = await _sendQueuedMarks();
    final queued = await _offlineQueue.readAll();
    if (isClosed) return;

    _tellRefusedMarks(refusedCount);
    if (state case final ServantNotebookLoaded loaded) {
      emit(loaded.copyWith(queuedMarksCount: queued.length));
    }
    if (queued.isNotEmpty || markId != _markSeq) return;
    if ((lastAnswer, state)
        case (
          final answer?,
          ServantNotebookLoaded(:final dayView),
        )
        when answer.day == dayView.day) {
      _showMarkAnswer(answer, mark: mark, shownDay: shownDay);
    }
  }

  /// Shows the Core's [updated] day after [mark]; [shownDay] is the day as
  /// it was shown before the mark.
  void _showMarkAnswer(
    DayView updated, {
    required QueuedMark mark,
    required DayView shownDay,
  }) {
    final shown = state;
    if (shown is! ServantNotebookLoaded) return;

    final loaded = shown.copyWith(
      dayView: updated,
      weekDays: [
        for (final weekDay in shown.weekDays)
          if (weekDay.day == updated.day) DayRangeItem.of(updated) else weekDay,
      ],
      watering: updated.fillsDrop(mark.item, before: shownDay)
          ? TreeWatering(mark.item)
          : null,
    );
    emit(switch (updated.progress.streakMilestone) {
      final days? => ServantNotebookNotified.from(
        loaded,
        StreakMilestoneReached(days),
      ),
      null => loaded,
    });
    if (updated.progress != shownDay.progress) unawaited(_reloadMedals());
  }

  /// Reads the medals again after a mark moved the servant's progress, so
  /// «أوسمتي» counts the day he just marked. A load since then brought newer
  /// ones; a failure keeps the medals shown until the next load.
  Future<void> _reloadMedals() async {
    final profileId = _profileId;
    if (profileId == null) return;

    final loadId = _loadSeq;
    try {
      final medals = await _notebookApi.getMedals(profileId);
      if (isClosed || loadId != _loadSeq) return;
      if (state case final ServantNotebookLoaded loaded
          when loaded.medals != medals) {
        emit(loaded.copyWith(medals: medals));
      }
    } on CoreApiException {
      return;
    }
  }

  Future<void> _sendQueuedMarksAndShowCount() async {
    final (:refusedCount, lastAnswer: _) = await _sendQueuedMarks();
    if (isClosed) return;
    _tellRefusedMarks(refusedCount);
    await _showQueuedCount();
  }

  void _tellRefusedMarks(int refusedCount) {
    if (refusedCount == 0) return;
    if (_notified(QueuedMarksRefused(refusedCount)) case final notified?) {
      emit(notified);
    }
  }

  Future<void> _showQueuedCount() async {
    final queued = await _offlineQueue.readAll();
    if (isClosed) return;
    if (state case final ServantNotebookLoaded loaded) {
      emit(loaded.copyWith(queuedMarksCount: queued.length));
    }
  }

  /// [notice] over the shown day; none while no day is shown.
  ServantNotebookNotified? _notified(ServantNotice notice) => switch (state) {
    final ServantNotebookLoaded loaded => ServantNotebookNotified.from(
      loaded,
      notice,
    ),
    _ => null,
  };

  /// A feature turned off answers 403 `feature_disabled`: reload the profile
  /// so its `features` hide the notebook.
  void _reloadFeatures() => unawaited(_bootstrap.load(force: true));

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    await _reconnectSubscription?.cancel();

    return super.close();
  }
}
