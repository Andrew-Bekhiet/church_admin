import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantNotebookCubit extends Cubit<ServantNotebookState> {
  final CoreNotebookApi _notebookApi;
  final OfflineMarkQueue _offlineQueue;
  final Uuid _uuid;

  ServantNotebookCubit({
    required CoreNotebookApi notebookApi,
    required OfflineMarkQueue offlineQueue,
    Uuid uuid = const Uuid(),
  }) : _notebookApi = notebookApi,
       _offlineQueue = offlineQueue,
       _uuid = uuid,
       super(
         ServantNotebookState(
           selectedDay: NotebookItemCatalog.formatIsoDay(clock.now()),
         ),
       );

  Future<void> loadDay(String profileId, {String? day}) async {
    final targetDay = day ?? state.selectedDay;
    emit(
      state.copyWith(
        isLoading: true,
        selectedDay: targetDay,
        errorMessage: () => null,
      ),
    );

    await _flushQueue();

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
      if (isClosed) return;

      final queued = await _offlineQueue.readAll();
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          dayView: () => results[0] as DayView,
          weekDays: results[1] as List<DayRangeItem>,
          medals: () => results[2] as MedalCollection,
          queuedMarksCount: queued.length,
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

  Future<void> markItem({
    required String profileId,
    required String itemKey,
    required int value,
  }) async {
    final currentDay = state.dayView;
    if (currentDay == null || !currentDay.editable) return;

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
      if (isClosed) return;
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
      if (isClosed) return;
      emit(
        state.copyWith(
          dayView: () => currentDay,
          errorMessage: () => exception.message,
        ),
      );
    }
  }

  Future<String?> recordSacrament({
    required String profileId,
    required String kind,
    required String date,
  }) async {
    try {
      await _notebookApi.recordSacrament(
        profileId: profileId,
        opId: _uuid.v4(),
        kind: kind,
        date: date,
      );

      return null;
    } on CoreApiException catch (exception) {
      return exception.message;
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
