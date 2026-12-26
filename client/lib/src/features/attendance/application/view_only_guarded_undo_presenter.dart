import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undoable_change.dart';
import 'package:material_ui/material_ui.dart' show VoidCallback;

final class ViewOnlyGuardedUndoPresenter implements AttendanceUndoPresenter {
  final AttendanceUndoPresenter _presenter;
  final bool Function() _isViewOnly;

  const ViewOnlyGuardedUndoPresenter(
    this._presenter, {
    required this._isViewOnly,
  });

  @override
  void showUndo({
    required String personName,
    required AttendanceUndoableChange change,
    required VoidCallback onUndo,
  }) {
    if (_isViewOnly()) return;

    _presenter.showUndo(
      personName: personName,
      change: change,
      onUndo: () {
        if (_isViewOnly()) {
          _presenter.showError('للعرض فقط، لا يمكن التراجع الآن');

          return;
        }

        onUndo();
      },
    );
  }

  @override
  void showError(String message) => _presenter.showError(message);
}
