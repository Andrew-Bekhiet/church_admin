import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';

typedef _ItemOfDay = ({String day, String item});

typedef _WaitingTap = ({QueuedMark tap, DayView shownBefore});

/// The servant's day while his marks go out: the newest day the Core sent,
/// with each tap still waiting for its answer drawn over it.
///
/// The Core takes a day's marks one at a time and answers each with the
/// whole day right after it; a mark sent again is answered with the day it
/// first wrote. So an answer is older than the day kept when the kept day
/// already holds what its mark set yet differs on another item, and a day
/// read while the day loads again is older than an answer kept since when it
/// lacks that answer's mark. An older day is never kept: another item's
/// answer cannot take back a mark still waiting or already answered, and
/// the day's completion, progress and place in the week come from one day.
class OptimisticDay {
  // The latest tap on each item that the Core has not answered yet, kept
  // offline or not, and the day shown before it.
  final Map<_ItemOfDay, _WaitingTap> _waitingTaps = {};

  DayView? _coreDay;

  // The item [_coreDay] answered a write of, when the Core sent it since the
  // day started loading again.
  String? _answeredSinceReload;

  /// The day starts loading again: no tap made before is drawn any more,
  /// and the day read replaces any answer kept before.
  void reload() {
    _waitingTaps.clear();
    _answeredSinceReload = null;
  }

  /// [day] has loaded. It replaces the day kept unless that day answers a
  /// write made since the reload began that [day] lacks: [day] was read
  /// before it.
  void load(DayView day) {
    if ((_coreDay, _answeredSinceReload) case (final kept?, final item?)
        when day.lacksMarkOf(kept, itemKey: item)) {
      return;
    }
    _coreDay = day;
    _answeredSinceReload = null;
  }

  /// Draws [tap] over the Core's day until the Core answers it;
  /// [shownBefore] is the day as it was shown before the tap.
  void draw(QueuedMark tap, {required DayView shownBefore}) =>
      _waitingTaps[(day: tap.day, item: tap.item)] = (
        tap: tap,
        shownBefore: shownBefore,
      );

  /// Stops drawing [tap], which the Core answered or refused, and returns
  /// the day shown before it. Null when it was not drawn: an older tap on
  /// the same item, or one made before the day loaded again, was not.
  DayView? stopDrawing(QueuedMark tap) {
    final itemOfDay = (day: tap.day, item: tap.item);
    final waiting = _waitingTaps[itemOfDay];
    if (waiting?.tap.opId != tap.opId) return null;
    _waitingTaps.remove(itemOfDay);

    return waiting?.shownBefore;
  }

  /// Keeps [answer], the Core's day right after a write of [itemKey], unless
  /// the day kept is newer.
  void keepIfNewer(DayView answer, {required String itemKey}) {
    if (_coreDay case final kept?
        when answer.isOlderAnswerThan(kept, itemKey: itemKey)) {
      return;
    }
    _coreDay = answer;
    _answeredSinceReload = itemKey;
  }

  /// [shown] with the Core's newest day, each tap still waiting drawn over
  /// it, and that day's place in the week.
  ServantNotebookLoaded drawOver(ServantNotebookLoaded shown) =>
      switch (_coreDay) {
        final coreDay? when coreDay.day == shown.dayView.day => shown.copyWith(
          dayView: _waitingTaps.values
              .where((waiting) => waiting.tap.day == coreDay.day)
              .fold<DayView>(
                coreDay,
                (day, waiting) =>
                    day.withOptimisticMark(waiting.tap.item, waiting.tap.value),
              ),
          weekDays: [
            for (final weekDay in shown.weekDays)
              if (weekDay.day == coreDay.day)
                DayRangeItem.of(coreDay)
              else
                weekDay,
          ],
        ),
        _ => shown,
      };
}
