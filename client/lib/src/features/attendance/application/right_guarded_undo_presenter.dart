import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undoable_change.dart';
import 'package:material_ui/material_ui.dart' show VoidCallback;

final class RightGuardedUndoPresenter implements AttendanceUndoPresenter {
  final AttendanceUndoPresenter _presenter;
  final bool Function() _hasRight;

  const RightGuardedUndoPresenter(this._presenter, {required this._hasRight});

  @override
  void showUndo({
    required String personName,
    required AttendanceUndoableChange change,
    required VoidCallback onUndo,
  }) {
    if (!_hasRight()) return;

    _presenter.showUndo(
      personName: personName,
      change: change,
      onUndo: () {
        if (!_hasRight()) {
          _presenter.showError(t.attendance.failure.recordingRightLost);

          return;
        }

        onUndo();
      },
    );
  }

  @override
  void showError(String message) => _presenter.showError(message);
}
