import 'dart:async';

import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before an editor is left with work it would lose sight of.
class UnsavedChangesGuard extends StatelessWidget {
  final bool hasUnsavedChanges;

  /// Whether a save is on its way, which leaving does not call back.
  final bool isSaving;

  final LeavingWords words;

  /// Runs once he chose to leave, before the screen closes.
  final VoidCallback? onLeaving;

  /// Closes the screen in place of a plain pop, which would hand nothing
  /// back to the one who opened it.
  final VoidCallback? closeWith;
  final Widget child;

  const UnsavedChangesGuard({
    required this.hasUnsavedChanges,
    required this.isSaving,
    required this.words,
    required this.child,
    this.onLeaving,
    this.closeWith,
    super.key,
  });

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !hasUnsavedChanges && !isSaving && closeWith == null,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      if (hasUnsavedChanges || isSaving) {
        unawaited(_popAfterConfirmingLeaving(context, result));
      } else {
        closeWith?.call();
      }
    },
    child: child,
  );

  Future<void> _popAfterConfirmingLeaving(
    BuildContext context,
    Object? result,
  ) async {
    final leaves = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: words.title,
        explanation: words.explanation,
        confirmLabel: words.confirmLabel,
        cancelLabel: words.cancelLabel,
        // Leaving a save that is on its way destroys nothing.
        isDestructive: !isSaving,
      ),
    );
    final isDiscarded = leaves ?? false;
    words.onAnswered?.call(isDiscarded);
    if (!isDiscarded) return;
    if (isSaving && onLeaving == null && context.mounted) {
      // The save may have failed while the question stood. A screen that sees
      // to his work itself on leaving has nothing more to ask.
      final guard = context.widget as UnsavedChangesGuard;
      if (!guard.isSaving && guard.hasUnsavedChanges) {
        return guard._popAfterConfirmingLeaving(context, result);
      }
    }
    onLeaving?.call();
    if (!context.mounted) return;
    if (closeWith case final close?) return close();
    context.popIfCurrent(result);
  }
}
