import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantNotebookCubit extends Cubit<ServantNotebookState> {
  final CoreNotebookApi _notebookApi;
  final OfflineMarkQueue _offlineQueue;
  final Uuid _uuid;
  int _loadSeq = 0;
  int _markSeq = 0;
  bool _isRecordingSacrament = false;

  ServantNotebookCubit({
    required this._notebookApi,
    required this._offlineQueue,
    this._uuid = const Uuid(),
  }) : super(
         ServantNotebookState(
           selectedDay: NotebookItemCatalog.formatIsoDay(clock.now()),
         ),
       );

  Future<void> loadDay(String profileId, {String? day}) async {
    final loadId = ++_loadSeq;
    _markSeq++;
    final targetDay = day ?? state.selectedDay;
    emit(
      state.copyWith(
        isLoading: true,
        selectedDay: targetDay,
        errorMessage: () => null,
      ),
    );

    await _flushQueue();
    if (isClosed || loadId != _loadSeq) return;

    try {
      final today = clock.now();
      final from = today.subtract(const Duration(days: 6));
      final results = await Future.wait([
        _notebookApi.getDay(profileId, targetDay),
        _notebookApi.getDayRange(
          profileId,
          from: NotebookItemCatalog.formatIsoDay(from),
          to: NotebookItemCatalog.formatIsoDay(today),
        ),
        _notebookApi.getMedals(profileId),
      ]);
      if (isClosed || loadId != _loadSeq) return;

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
    } on CoreApiException catch (exception) {
      if (isClosed || loadId != _loadSeq) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> markItem({
    required String profileId,
    required String itemKey,
    required int value,
  }) async {
    final currentDay = state.dayView;
    if (currentDay == null || !currentDay.editable) return;

    final markId = ++_markSeq;
    final opId = _uuid.v4();
    emit(
      state.copyWith(
        dayView: () => currentDay.withOptimisticMark(itemKey, value),
      ),
    );

    try {
      final updated = await _notebookApi.markItem(
        profileId: profileId,
        day: currentDay.day,
        opId: opId,
        item: itemKey,
        value: value,
      );
      if (isClosed || markId != _markSeq) return;
      emit(state.copyWith(dayView: () => updated));
    } on CoreNetworkException {
      await _offlineQueue.enqueue(
        QueuedMark(
          opId: opId,
          profileId: profileId,
          day: currentDay.day,
          item: itemKey,
          value: value,
          createdAt: clock.now().toUtc(),
        ),
      );
      final queued = await _offlineQueue.readAll();
      if (isClosed) return;
      emit(state.copyWith(queuedMarksCount: queued.length));
    } on CoreApiException catch (exception) {
      if (isClosed || markId != _markSeq) return;
      emit(
        state.copyWith(
          dayView: () => currentDay,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<String?> recordSacrament({
    required String profileId,
    required String kind,
    required String date,
  }) async {
    if (_isRecordingSacrament) return null;
    _isRecordingSacrament = true;
    try {
      await _notebookApi.recordSacrament(
        profileId: profileId,
        opId: _uuid.v4(),
        kind: kind,
        date: date,
      );

      return null;
    } on CoreApiException catch (exception) {
      return exception.userMessage;
    } finally {
      _isRecordingSacrament = false;
    }
  }

  Future<void> _flushQueue() async {
    await _offlineQueue.flush(
      (mark) => _notebookApi.markItem(
        profileId: mark.profileId,
        day: mark.day,
        opId: mark.opId,
        item: mark.item,
        value: mark.value,
      ),
    );
  }
}
