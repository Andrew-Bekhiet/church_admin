import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';

sealed class HistoryTracking {
  const HistoryTracking();
}

final class TrackedHistory extends HistoryTracking {
  final HistoryKind kind;
  final ViewableWithID owner;

  const TrackedHistory(this.kind, this.owner);
}

final class UntrackedHistory extends HistoryTracking {
  const UntrackedHistory();
}
