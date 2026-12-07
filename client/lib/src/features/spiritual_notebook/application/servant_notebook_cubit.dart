import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';

/// The servant's own notebook: one day, the week strip and his medals.
///
/// It loads for the profile [SpiritualNotebookBootstrapCubit] holds, and
/// again whenever that profile changes. Marks kept offline go out when it
/// loads and when the network comes back.
class ServantNotebookCubit extends Cubit<ServantNotebookState> {
  static const String notebookFeature = 'notebook';
  static const int _weekStripDays = 7;

  final CoreNotebookApi _notebookApi;
  final OfflineMarkQueue _offlineQueue;
  final SpiritualNotebookBootstrapCubit _bootstrap;
  final Uuid _uuid;

  /// The `op_id` of the latest tap on each item of a day: an older tap that
  /// fails for want of network must not be queued over it.
  final Map<({String day, String item}), String> _latestOpIds = {};

  /// One `op_id` per sacrament the servant is recording, kept until the Core
  /// answers, so a retry after a lost answer is the same action.
  final Map<({SacramentKind kind, String date}), String> _sacramentOpIds = {};

  StreamSubscription<CoreProfile>? _profileSubscription;
  StreamSubscription<bool>? _reconnectSubscription;
  String? _profileId;
  int _loadSeq = 0;
  int _markSeq = 0;
  bool _isRecordingSacrament = false;

  ServantNotebookCubit({
    this._uuid = const Uuid(),
    CoreNotebookApi? notebookApi,
    OfflineMarkQueue? offlineQueue,
    SpiritualNotebookBootstrapCubit? bootstrap,
    Stream<bool>? connectivity,
  }) : _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       _offlineQueue =
           offlineQueue ??
           globalProviderContainer.read(offlineMarkQueueProvider),
       _bootstrap = bootstrap ?? SpiritualNotebookBootstrapCubit.I,
       super(ServantNotebookState(selectedDay: CairoDay.today().wire)) {
    _profileSubscription = _bootstrap.stream
        .startWith(_bootstrap.state)
        .map((bootstrapState) => bootstrapState.profile)
        .whereType<CoreProfile>()
        .where((profile) => profile.hasFeature(notebookFeature))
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
    emit(
      state.copyWith(isLoading: true, selectedDay: day, loadError: () => null),
    );

    await _sendQueuedMarks();
    if (isClosed || loadId != _loadSeq) return;

    try {
      final today = CairoDay.today();
      final results = await Future.wait([
        _notebookApi.getDay(profileId, day),
        _notebookApi.getDayRange(
          profileId,
          from: today.plusDays(1 - _weekStripDays).wire,
          to: today.wire,
        ),
        _notebookApi.getMedals(profileId),
      ]);
      final queued = await _offlineQueue.readAll();
      if (isClosed || loadId != _loadSeq) return;

      emit(
        state.copyWith(
          isLoading: false,
          dayView: () => results.first as DayView,
          weekDays: results[1] as List<DayRangeItem>,
          medals: () => results[2] as MedalCollection,
          queuedMarksCount: queued.length,
        ),
      );
    } on CoreFeatureDisabledException {
      if (isClosed || loadId != _loadSeq) return;
      emit(state.copyWith(isLoading: false));
      _reloadFeatures();
    } on CoreApiException catch (exception) {
      if (isClosed || loadId != _loadSeq) return;
      emit(
        state.copyWith(
          isLoading: false,
          loadError: () => exception.userMessage,
        ),
      );
    }
  }

  /// Sets [itemKey] of the shown day to [value], at once on screen.
  ///
  /// While earlier marks wait in the offline queue, this one waits behind
  /// them, so a mark kept offline never lands after it.
  Future<void> markItem({required String itemKey, required int value}) async {
    final profileId = _profileId;
    final currentDay = state.dayView;
    if (profileId == null || currentDay == null || !currentDay.editable) {
      return;
    }

    final markId = ++_markSeq;
    final mark = QueuedMark(
      opId: _uuid.v4(),
      profileId: profileId,
      day: currentDay.day,
      item: itemKey,
      value: value,
      createdAt: clock.now().toUtc(),
    );
    _latestOpIds[(day: mark.day, item: mark.item)] = mark.opId;
    emit(
      state.copyWith(
        dayView: () => currentDay.withOptimisticMark(itemKey, value),
      ),
    );

    final hasQueuedMarks = (await _offlineQueue.readAll()).isNotEmpty;
    if (hasQueuedMarks) {
      await _queueBehindEarlierMarks(mark, markId);

      return;
    }

    try {
      final updated = await _notebookApi.markItem(
        profileId: profileId,
        day: mark.day,
        opId: mark.opId,
        item: mark.item,
        value: mark.value,
      );
      if (isClosed || markId != _markSeq) return;
      _showMarkAnswer(updated);
    } on CoreNetworkException {
      final isLatestTapOnItem =
          _latestOpIds[(day: mark.day, item: mark.item)] == mark.opId;
      if (!isLatestTapOnItem) return;
      await _offlineQueue.enqueue(mark);
      await _showQueuedCount();
    } on CoreApiException catch (exception) {
      if (isClosed || markId != _markSeq) return;
      emit(
        state.copyWith(
          dayView: () => currentDay,
          notice: ServantActionFailed(exception.userMessage),
        ),
      );
      if (exception is CoreFeatureDisabledException) _reloadFeatures();
    }
  }

  /// Records [kind] for today in Cairo. A second tap while one is being
  /// recorded does nothing.
  Future<void> recordSacrament(SacramentKind kind) async {
    final profileId = _profileId;
    if (profileId == null || _isRecordingSacrament) return;
    _isRecordingSacrament = true;

    final action = (kind: kind, date: CairoDay.today().wire);
    final opId = _sacramentOpIds[action] ??= _uuid.v4();
    try {
      await _notebookApi.recordSacrament(
        profileId: profileId,
        opId: opId,
        kind: kind.wire,
        date: action.date,
      );
      _sacramentOpIds.remove(action);
      if (isClosed) return;
      emit(state.copyWith(notice: SacramentRecorded(kind)));
    } on CoreApiException catch (exception) {
      if (exception is! CoreNetworkException) _sacramentOpIds.remove(action);
      if (isClosed) return;
      emit(state.copyWith(notice: ServantActionFailed(exception.userMessage)));
    } finally {
      _isRecordingSacrament = false;
    }
  }

  void _ignorePendingMarkAnswers() => _markSeq++;

  /// Sends the offline queue and tells the servant about marks the Core
  /// refused. Returns the Core's answer to the last mark that went through.
  Future<DayView?> _sendQueuedMarks() async {
    DayView? lastAnswer;
    final refused = await _offlineQueue.sendQueuedMarksUntilFirstFailure((
      mark,
    ) async {
      lastAnswer = await _notebookApi.sendQueuedMark(mark);
    });
    if (!isClosed && refused.isNotEmpty) {
      emit(state.copyWith(notice: QueuedMarksRefused(refused.length)));
    }

    return lastAnswer;
  }

  Future<void> _queueBehindEarlierMarks(QueuedMark mark, int markId) async {
    await _offlineQueue.enqueue(mark);
    final lastAnswer = await _sendQueuedMarks();
    final queued = await _offlineQueue.readAll();
    if (isClosed) return;

    emit(state.copyWith(queuedMarksCount: queued.length));
    if (queued.isNotEmpty || markId != _markSeq) return;
    if (lastAnswer case final answer? when answer.day == state.dayView?.day) {
      _showMarkAnswer(answer);
    }
  }

  void _showMarkAnswer(DayView updated) => emit(
    state.copyWith(
      dayView: () => updated,
      notice: switch (updated.progress.streakMilestone) {
        final days? => StreakMilestoneReached(days),
        null => null,
      },
    ),
  );

  Future<void> _sendQueuedMarksAndShowCount() async {
    await _sendQueuedMarks();
    await _showQueuedCount();
  }

  Future<void> _showQueuedCount() async {
    final queued = await _offlineQueue.readAll();
    if (isClosed) return;
    emit(state.copyWith(queuedMarksCount: queued.length));
  }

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
