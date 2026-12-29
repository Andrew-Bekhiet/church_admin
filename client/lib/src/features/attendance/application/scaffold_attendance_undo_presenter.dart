import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undoable_change.dart';
import 'package:material_ui/material_ui.dart';

final class ScaffoldAttendanceUndoPresenter implements AttendanceUndoPresenter {
  const ScaffoldAttendanceUndoPresenter();

  @override
  void showUndo({
    required String personName,
    required AttendanceUndoableChange change,
    required VoidCallback onUndo,
  }) {
    scaffoldMessenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            t.attendance.undo.message(change: change, personName: personName),
          ),
          action: SnackBarAction(
            label: t.attendance.undo.action,
            onPressed: onUndo,
          ),
        ),
      );
  }

  @override
  void showError(String message) {
    scaffoldMessenger
      ?..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
