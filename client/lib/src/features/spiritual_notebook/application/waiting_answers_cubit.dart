import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The questions of a day that have words on the phone the day does not show,
/// by item key.
class WaitingAnswersCubit extends Cubit<Set<String>> {
  final AnswerDraftStore _drafts;
  ({String profileId, String day})? _shown;
  bool _hasDroppedOld = false;
  int _loadSeq = 0;

  WaitingAnswersCubit({AnswerDraftStore? drafts})
    : _drafts =
          drafts ?? globalProviderContainer.read(answerDraftStoreProvider),
      super(const {});

  /// Drops the drafts [day] shows as saved and those of days long past.
  Future<void> dropSavedDraftsThenLoad(String profileId, DayView day) async {
    final loadId = ++_loadSeq;
    // A question has the same key every day it is asked.
    final shown = (profileId: profileId, day: day.day);
    if (shown != _shown && state.isNotEmpty) emit(const {});
    _shown = shown;
    if (!_hasDroppedOld) {
      _hasDroppedOld = true;
      await _drafts.removeOlderThan(
        CairoDay.today().plusDays(-AnswerDraftStore.keptDays),
      );
    }
    final waiting = <String>{};
    for (final item in day.questionItems) {
      final id = AnswerDraftId(
        profileId: profileId,
        day: day.day,
        itemKey: item.key,
      );
      final stored = await _drafts.read(id);
      if (stored == null) continue;
      if (stored.draft.isHeldAs(item.answer)) {
        await _drafts.removeIfHolds(id, stored.draft);
      } else {
        waiting.add(item.key);
      }
    }
    if (!isClosed && loadId == _loadSeq) emit(waiting);
  }
}
